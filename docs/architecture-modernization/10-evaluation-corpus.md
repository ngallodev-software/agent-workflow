# 10 — Evaluation Corpus

**Status:** design approved for creation (Gate C). This text is the S0/S1
design; fixtures were authored later in the benchmark repository (see 16 and
the table below). No task text is invented here. Every entry names an existing
source or is marked `TO-BE-AUTHORED` with an explicit owner decision.

## Principles

1. Reuse existing benchmark suites and external targets before authoring tasks.
2. Every task is frozen and content-addressed before its first run.
3. Hidden oracles and canaries never enter the agent's environment.
4. Include tasks where Agent-Workflow may lose, not only tasks where it may win.
5. Prefer tasks with deterministic or inspectable evaluation.
6. Keep the pilot small; expand only where a result would change a decision.
7. Historical tasks and results are never modified.

## Task classes and candidate sources

| # | Class | Candidate source | Status |
|---|---|---|---|
| 1 | Small straightforward task | `priority-picker-fast-v1` | Existing suite |
| 2 | Medium implementation requiring exploration | `priority-picker-v2` | Existing suite |
| 3 | Large multi-file change | `priority-picker-v2` full task or external target | To select |
| 4 | Multi-step task requiring durable state | Agent-Workflow workflow/recovery fixtures | To select |
| 5 | Task benefiting from parallel execution | Multi-part fixture with independent deliverables | TO-BE-AUTHORED |
| 6 | Task where parallelism may harm | Tightly coupled single-artifact change | TO-BE-AUTHORED |
| 7 | Ambiguous requirements requiring planning | `priority-picker-v2` with a deliberate ambiguity variant | To select |
| 8 | Strict specification compliance | OpenSpec-imported small change | To materialize |
| 9 | Task with tool failures | Existing fixture plus injected tool failure | TO-BE-AUTHORED |
| 10 | Recovery after interruption | Kill/restart mid-run fixture | To select |
| 11 | Security-sensitive operation | Path-containment / permission fixture | To select |
| 12 | Substantial context retrieval | External target: `codebase-memory-cli` or `Herdr` manifest | Existing target mechanism |
| 13 | Repeated context loading dominates | Large repository target with repeated lookups | To select |
| 14 | Objective artifact evaluation | `priority-picker-v2` deterministic scoring | Existing suite |
| 15 | Simple task where a direct agent may win | Class 1 duplicate run under NATIVE | Existing suite |

No new benchmark repository is created. Suites are materialized through the
existing benchmark CLI; external targets use the existing versioned target
manifests.

## Pilot subset (first execution)

Six tasks, one repetition per arm initially:

| Pilot ID | Class | Source | Why in the pilot |
|---|---|---|---|
| P1 | 1/15 | `priority-picker-fast-v1` | Small work; detects orchestration overhead |
| P2 | 2/14 | `priority-picker-v2` | Medium implementation with scoring |
| P3 | 3 | `priority-picker-v2` full or external target | Multi-file cost |
| P4 | 10 | Recovery fixture | Tests whether durability earns its cost |
| P5 | 12 | External target (`codebase-memory-cli`) | Context-heavy realistic work |
| P6 | 7/8 | OpenSpec-imported small change | Specification-driven path |

P6 doubles as the OpenSpec integration evidence. The semantic arms (JEV/SNAP)
run as additional configurations over P2/P5/P6 rather than new tasks, so the
task is held constant.

## Pilot selections (2026-12-12)

| Pilot ID | Selected source | Decision |
|---|---|---|
| P1 | `priority-picker-fast-v1` | Selected |
| P2 | `priority-picker-v2` | Selected |
| P3 | `priority-picker-v3` | Selected |
| P4 | Harness-level interruption of P2 | Selected |
| P5 | `codebase-memory-cli` external target | Selected; target available locally |
| P6 | Authored OpenSpec change over a small fixture | Approved and authored: `agent-workflow-benchmark/src/agent_workflow_benchmark/assets/pilot/p6-openspec/` |

Configuration decisions:

- Executor: `codex` with `gpt-6-luna`, already configured for both benchmark and
  Agent-Workflow arms. An opencode/Savant executor config does not exist yet.
- Repetitions: one per arm/task for the pilot; any decision claim needs at least
  three paired repetitions.
- Budget: pre-approved by the owner; no fixed per-stage cap.
- Semantic arms: JEV/SNAP on P2, P5, P6, with AW+JEV/AW+SNAP only if the native
  comparison is inconclusive. Skill or instruction improvements may be needed
  before JEV/SNAP can improve Agent-Workflow.
- Publication: results are published even when inconclusive, on the GitHub
  repository pages and the portfolio site.
- Security-sensitive task: deferred.

Materialized sources, digests and the interruption protocol are recorded in
[`pilot-manifest.json`](pilot-manifest.json). P1–P3 are exported through the
benchmark suite-export path; P5 uses the existing `codebase-memory-cli` target
manifest; P6 is the authored OpenSpec fixture. P4's interruption/resume driver
is implemented; a live recovery run remains.

## Task entry schema

Each materialized task records:

```text
task_id, class[], source, fixture_digest, requirements_digest,
expected_artifacts[], evaluation{deterministic[], rubric_id, judge_config},
independence_class, contamination_risk, cost_tier, status
```

`fixture_digest` is SHA-256 of the immutable task tree. `status` is one of
`candidate`, `frozen`, `retired`.

## Coverage matrix (pilot)

| Dimension | Covered by |
|---|---|
| Small work | P1 |
| Medium implementation | P2 |
| Multi-file | P3 |
| Durable/recovery | P4 |
| Context-heavy | P5 |
| Specification-driven | P6 |
| Deterministic scoring | P1, P2, P3 |
| Ambiguity | P6 (planning) |
| Security-sensitive | Not in pilot; add before a security claim |
| Tool failure | Not in pilot; add before a reliability claim |
| Parallel benefit/harm | Not in pilot; add before a parallelism claim |

The matrix is deliberately incomplete for the pilot. Claims outside the pilot
coverage are not permitted.

## Contamination controls

- Hidden oracle and canary stored outside the agent workspace; canary scanned in
  sealed artifacts after execution.
- Fresh worktree and state root per run.
- No prior solution, patch, or report in the agent's context.
- Record whether the model has seen the task repository before (public-repo
  class) and prefer held-out or modified tasks where contamination is plausible.
- The same fixture bytes are used for every arm.
- The evaluator does not see arm identity.

## Freeze and versioning

1. Materialize the task.
2. Compute digests and record the manifest.
3. Run a no-op/control check (the fixture must fail its public check before the
   fix where applicable).
4. Freeze; any change creates a new task version.
5. Never edit a frozen task to improve a result.

## Open questions

- Which existing Agent-Workflow fixture best represents durable recovery?
- Is there a security-sensitive fixture with a deterministic oracle?
- Should P3 use the full Priority Picker or the external target?
- How much of the corpus is affordable in the first pilot?
