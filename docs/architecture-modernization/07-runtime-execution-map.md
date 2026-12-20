# 07 — Runtime Execution Map

**Investigation date:** 2026-12-12
**Baseline:** `agent-workflow` `068ca99`, version 0.13.0.
**Evidence:** source inspection, `docs/ARCHITECTURE.md`, and Codebase Memory
call-graph traces (`codebase-memory-cli trace delegate --direction outbound`).
Statements about module responsibility are source-backed; statements about
human intent are marked inference.

## Entry points

Codebase Memory lists 12 entry points. The relevant runtime ones are:

| Entry | File |
|---|---|
| `agent-workflow` CLI | `src/agent_workflow/cli.py:main` |
| MCP server | `src/agent_workflow/mcp/server.py:main` |
| Worker runner | `src/agent_workflow/runner.py:main` |
| Release evidence | `src/agent_workflow/release_evidence.py:main` |
| Evidence CLI | `tools/evidence_cli.py:main` |

The CLI is the primary interface. The MCP server is a read-only projection over
shared services, not a second engine.

## High-level path

```text
operator/host
  -> CLI parse (profile-scoped)
  -> delegate
       -> worktree create (or use existing workdir)
       -> Agent Run prepare (contract, prompt, baseline, evaluation)
       -> Agent Run start (headless) or external binding
  -> worker runs in isolated process group
       -> messages / steering / progress
       -> completion handoff
  -> finalize + seal evidence
  -> evaluation
  -> review
  -> acceptance
```

## Stage detail

### 1. Bootstrap and parse

`cli.py:main` resolves the requested top-level command, bootstraps settings and
plugins, validates decision configuration, builds only the parser branch needed
for that command (command profiles), parses arguments, and dispatches to a
`cli_handlers/*` function.

- Command profiles: `implementation`, `review`, `orchestrator`
  (`command_catalog.py`). Profiles narrow which leaf commands a worker sees;
  they are not a second authority.
- Plugin loading is conditional on the command and configuration.

### 2. Delegation

`cli_handlers/delegate.py` -> `delegation.delegate`.

`delegate` is documented as composing worktree creation and Agent Run launch
"without adding new authority". A Codebase Memory outbound trace reports 110
callees, including:

- `worktrees.create` and Git snapshot/clean checks;
- `agent_runs.prepare` and `agent_runs.start`;
- `run_lifecycle.initialize_execution` / `transition_execution`;
- `process.spawn_detached`;
- `decisions.require_decision_runtime_ready`;
- contract validation, receipts, identity, and status projection writes.

Exactly one of `--repo` or `--workdir` is required. Dirty worktrees are
fail-closed unless `--allow-dirty` records an explicit launch baseline.

### 3. Agent Run preparation

`agent_runs.prepare` / `_prepare`:

- resolves `--pack`/`--job` into a bound task;
- writes the job binding, launch prompt, Agent Run contract, and worker plan;
- captures the source baseline and worktree provenance;
- prepares evaluation assets when an evaluation path is supplied;
- initializes the execution journal and status projection.

The contract is immutable once prepared. Preparation does not start a process.

### 4. Start (headless)

`agent_runs.start`:

1. requires the decision runtime to be ready;
2. synchronizes the status projection from lifecycle authority;
3. refuses unless authoritative state is `prepared` and worker mode is
   `headless`;
4. spawns the prepared runner as a detached process group;
5. transitions the lifecycle to `running`, recording worker ID, PID, process
   group, and start time.

External runs are not started by this function; the external host binds and
launches them through the external-worker contract.

### 5. Worker execution

`runner.execute` builds the controlled child environment, launches the executor
process, mirrors output, and drains the control bridge. The worker:

- receives durable messages and steering;
- writes progress and evidence;
- invokes the public completion route (`agent finish` via the runner path);
- never holds host lifecycle authority.

`worker_completion.py` owns the completion handoff; `messages.py`,
`steering.py`, `events.py`, and `journal.py` own persist-first communication.

### 6. Observation and supervision

`agent_runs.observe`, `supervisor.py`, `orchestrator_supervisor.py`, and
`health.py` reconcile process liveness, durable progress, incidents, and bounded
remediation. Mutable liveness observations do not replace run authority.

### 7. Finalization, evidence, and metrics

`finalization.py`, `receipts.py`, `provider_evidence.py`, `metrics.py`, and
`ledger.py` produce the terminal evidence:

- provider accounting is parsed, identity-checked, merged fail-closed, and
  content-addressed;
- missing cost is recorded as unavailable, not zero;
- the final receipt is sealed; after sealing it is the immutable outcome;
- `final-status.json` and `final-receipt.json` outrank projections.

### 8. Evaluation

`evaluation.py` and `eval/*` execute acceptance commands, score outcomes, handle
trials/attempts, and produce reports. Evaluation is separate from completion and
from review.

### 9. Review and acceptance

Review consumes sealed completion evidence (`approval.py`, `index_review.py`,
`run_collections.py`). Acceptance is a separate lifecycle disposition; a worker
exit, evaluation success, or UI state never authorizes acceptance.

### 10. Workflow orchestration

`workflow.py`, `workflow_service.py`, `scheduler.py`, `hierarchy/`,
`task_chains.py`, and `delegation.py` maintain workflow DAG state, dependency
eligibility, approvals, child Agent Run bindings, and narrowing delegation
contracts. The scheduler reconstructs state from normalized snapshots plus
append-only events and reconciles running children against durable evidence.

### 11. Projections and read surfaces

`index_*` modules synchronize the rebuildable SQLite projection from durable
evidence. `mcp/server.py` exposes bounded read-only queries. Projection errors
are isolated per run and never rewrite source evidence.

## Lifecycle state authority (verified)

`run_lifecycle.py` defines:

```text
prepared -> running | interruption_requested | terminated | retired | failed
running  -> interruption_requested | completed | failed | interrupted | terminated
interruption_requested -> completed | failed | interrupted | terminated
completed | failed | interrupted | terminated -> (terminal)
```

`status.json` is a projection. Code deciding whether a run is active or terminal
must consult lifecycle/receipt authority.

## Where model calls actually occur

- **Inside the worker executor** (Codex/Claude or another configured agent),
  not in the deterministic lifecycle.
- **Optional semantic routing** (`semantic/typesafe.py`,
  `decision_checkpoint.py`) for three bounded routing questions, in
  `typesafe`/`comparative` modes only.
- **Optional evaluation/benchmark adapters** (`inspect_adapter.py`,
  `comparative_eval*.py`, benchmark plugin).
- **Optional JEV/SNAP skills**, which advise an agent but are not imported by
  the runtime.

This matters for cost attribution: Agent-Workflow's own model-call surface is
small; most token consumption is worker context, coordination messages, prompt
packs, and repeated agent work.

## Failure and retry behavior

- Retries are new Agent Runs with lineage (`agent-run restart`), prepared
  before start; the original run is not mutated.
- Preparation is idempotent against an existing matching run
  (`_matching_existing_run`).
- Workers are fail-closed on dirty worktrees unless an explicit baseline is
  recorded.
- External runs cannot use AW process-ownership operations without a binding.
- Supervision remediation is bounded and journaled; acceptance is never
  automatic.

## Open questions

- Which runtime stages dominate wall time and token cost is **unknown** until
  the measurement foundation exists.
- Whether the orchestrator/hierarchy machinery earns its cost on typical tasks
  is **unproven**; it is a prime ablation candidate.
- Whether external-host integration complexity is justified by actual usage is
  **unknown**.
