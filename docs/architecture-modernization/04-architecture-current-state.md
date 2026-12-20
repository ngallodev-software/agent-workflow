# 04 — Architecture Current State

**Investigation date:** 2026-12-12
**Baseline:** `agent-workflow` `068ca99`, `master`, version 0.13.0.
**Evidence:** `README.md`, `docs/ARCHITECTURE.md`, source tree, and a refreshed
Codebase Memory index (8188 nodes / 23313 edges; 18 node labels, 26 edge types;
229 Python files indexed across the repository).

## What Agent-Workflow is today

Agent-Workflow is a **durable, host-independent workflow authority** for
coding-agent work. It owns execution identity, contracts, worktrees and source
provenance, durable messaging, evidence, evaluation, review, and acceptance. It
does not own terminal layout, panes, or an interactive UI.

```text
Workflow
  └── Task
       └── Agent Run        (immutable execution contract)
            └── Worker      (headless or external)
```

An Agent Run is one durable execution of a task. A retry creates a new Agent Run
with lineage rather than mutating the old identity. A Worker is an execution
actor whose `worker_id` is independent of OS PID or host identity.

## Authority layers (verified against `docs/ARCHITECTURE.md`)

| Layer | Contents |
|---|---|
| Immutable authority | Agent Run contract, source baseline/provenance, delegation contract, sealed evidence and receipts, workflow definitions and accepted result contracts |
| Append-only authority | Execution lifecycle journal, steering/progress/acknowledgement/completion events, hierarchy journals, incidents/remediation, evaluation/review evidence journals |
| Rebuildable projections | `status.json`, worker liveness, SQLite index, external-host bindings, display metadata |

After sealing, `final-status.json` and `final-receipt.json` are the immutable
execution outcome. Projections may be deleted and rebuilt without changing
workflow identity.

## Separations the system enforces

```text
worker exit != completion
completion != evaluation
successful evaluation != review
review != acceptance
```

Delivery of a message is not acknowledgement. A UI status is not acceptance
authority. A provider event stream is untrusted until parsed, identity-checked,
validated, and merged.

## Component map (source-verified file names)

| Responsibility | Main modules |
|---|---|
| CLI entry and parsing | `cli.py`, `cli_parser.py`, `cli_handlers/*.py`, `command_catalog.py`, `cli_contract.py`, `cli_output.py`, `cli_runtime.py` |
| Configuration and plugins | `config.py`, `plugins.py`, `plugin_api.py`, `manifests.py`, `trust.py`, `compatibility.py`, `routing.py`, `decisions.py` |
| Agent Run lifecycle | `agent_runs.py`, `run_lifecycle.py`, `lifecycle.py`, `finalization.py`, `completion.py`, `receipts.py`, `contracts.py`, `agent_run_artifacts.py`, `agent_run_control.py`, `agent_run_paths.py`, `agent_identity.py`, `bindings.py`, `external_bindings.py`, `external_host_projection.py`, `approval.py` |
| Worker execution | `runner.py`, `process.py`, `executors.py`, `native_jobs.py`, `worker_completion.py`, `supervisor.py`, `orchestrator_supervisor.py`, `orchestrator_inbox.py`, `health.py` |
| Messaging and steering | `messages.py`, `steering.py`, `events.py`, `journal.py`, `consumer_cursors.py` |
| Workflow, hierarchy, delegation | `workflow.py`, `workflow_service.py`, `scheduler.py`, `hierarchy/`, `delegation.py`, `task_chains.py`, `task_integration.py`, `workflow_receipt.py`, `workflow_templates.py` |
| Worktrees and Git | `worktrees.py`, `git.py`, `path.py`, `path_security.py` |
| Evidence, metrics, ledger | `provider_evidence.py`, `metrics.py`, `ledger.py`, `release_evidence.py`, `journal.py` |
| Evaluation | `evaluation.py`, `eval/*` (assessment, attempts, commands, compare, junit, oracles, outcomes, reporting, scope, scoring, templating, trials) |
| Semantic providers | `semantic/typesafe.py`, `decision_checkpoint.py`, `comparative_eval*.py` |
| OpenSpec and packs | `openspec_import.py`, `pack.py`, `assets/prompt-pack-root/` |
| SQLite projection | `index_db.py`, `index_schema.py`, `index_store.py`, `index_sources.py`, `index_integrity.py`, `index_queries.py`, `index_review.py` |
| MCP boundary | `mcp/server.py` |
| Runtime support | `runtime/environment.py`, `runtime/redaction.py`, `state.py`, `policy.py`, `preflight.py`, `doctor.py`, `diagnostics.py`, `archive.py`, `repository_closeout.py`, `terminal_pipeline.py`, `context_efficiency.py` |
| Optional integrations | `integrations/swebench.py`, `inspect_adapter.py` |

This map is organizational. It does not claim each module is independently
necessary; that is the subject of the value audit.

## Interfaces

- **CLI:** `agent-workflow`, the primary operator and worker interface. Command
  profiles narrow the visible command set by role (`implementation`, `review`,
  `orchestrator`).
- **MCP:** `agent-workflow-mcp`, a local stdio, bounded read-only adapter over
  shared application services (not a second workflow engine).
- **Public JSON contracts:** documented in `docs/PUBLIC_JSON_API.md`.
- **Plugin API:** trusted plugins with manifests and allowlists
  (`docs/PLUGIN_API.md`); the benchmark harness is the main plugin.
- **Skills:** 7 in-tree skills (`agent-workflow`, `agent-workflow-orchestrator`,
  `delegated-implementation`, `phase-gate-review`, `prompt-pack-builder`,
  `release-drift-auditor`, `repo-simplification`).
- **Prompt packs:** 12 entries in `prompt-packs/`, including archived
  `.tar.zst` packs.

## Execution modes

- **Headless worker:** Agent-Workflow launches and owns a detached process
  group, records ownership, observes it, and can interrupt or terminate it.
- **External worker:** Agent-Workflow prepares immutable artifacts and a launch
  plan; another host launches the worker. Process-ownership lifecycle operations
  remain unavailable unless an explicit binding exists.

## Decision policy modes

Configuration selects `deterministic`, `typesafe`, or `comparative` semantic
decision behavior. The live TypeSafe surface is limited to three routing
questions (`routing.task_class`, `routing.interaction_required`,
`routing.semantic_risk`); the provider returns evidence and the host policy
remains authoritative. Explicit roles bypass semantic routing.

## State and storage

- Durable state lives under an XDG state root as JSON/JSONL journals and sealed
  artifacts (`agent-workflow.yaml`: `state_model: xdg-json-files`).
- SQLite is a rebuildable operational projection, never inside a delegated
  worktree.
- Raw prompts, message bodies, credentials, and unrestricted provider payloads
  are excluded from the index projection.

## Explicit non-goals

- Workspace, pane, window, or terminal layout.
- Being an interactive host UI.
- Becoming a generic SQL interface.
- Host identity as execution authority.

## Scale observations

- Working tree: 291 MB including `.venv`, `build/`, and data artifacts.
- 137 Python files under `src/`; the Codebase Memory index covers 229 Python
  files repository-wide.
- One mandatory execution path with optional plugin, semantic, evaluation, and
  MCP surfaces.

No judgment about which components are worth their cost is made here; see the
checkpoint report and the preliminary mechanism hypotheses in `README.md`.
