# Agent-Workflow Architecture Modernization

**Status:** Checkpoint 1 (repository and architecture reconciliation) complete,
and the approved reconciliation actions were executed on 2026-12-12: branches
and worktrees were retired per Gate A, documentation was archived to
`docs/history/`, `openspec/` was created with the validated
`measurement-foundation` change, and the measurement contract, corpus,
experimental design, and baseline plan were written. No runtime simplification
was implemented.

**Investigation date:** 2026-12-12 (local environment).
**Primary repository:** `agent-workflow` at `068ca99` (`master`, version 0.13.0).
**Method:** filesystem and Git discovery, Codebase Memory CLI index refresh
(`codebase-memory-cli dev`, 8188 nodes / 23313 edges for `agent-workflow`),
source inspection, OpenSpec and benchmark repository inspection, and reading of
the JEV/SNAP/TypeSafe integration sources. No comparative model benchmark was run.

## Evidence legend

Every claim in this package is labeled or contextually attributable as one of:

| Label | Meaning |
|---|---|
| **Verified** | Observed directly in the environment, Git, or source at the stated revision. |
| **Measured** | A number produced by the Codebase Memory index, file counts, or an existing benchmark record. No new benchmark measurements were produced. |
| **Inference** | A conclusion drawn from source/docs/commits but not directly executed. |
| **Hypothesis** | A testable proposition that still needs an experiment. |
| **Open question** | Unknown; requires evidence or a decision. |

No token or cost saving in this package is presented as measured. Historical
benchmark observations are quoted only from the existing results repository.

## Document index

| Document | Content |
|---|---|
| [00-repository-inventory.md](00-repository-inventory.md) | Repository topology, roles, revisions, worktrees |
| [01-git-reconciliation.md](01-git-reconciliation.md) | Branch/worktree/stash inventory and proposed dispositions (Gate A) |
| [02-dependency-topology.md](02-dependency-topology.md) | Real runtime dependencies versus historical associations |
| [03-authority-and-conflicts.md](03-authority-and-conflicts.md) | Sources of truth and unresolved contradictions |
| [04-architecture-current-state.md](04-architecture-current-state.md) | What Agent-Workflow is today, verified against source |
| [06-documentation-reconciliation.md](06-documentation-reconciliation.md) | Documentation classification and archival/deletion manifest |
| [07-runtime-execution-map.md](07-runtime-execution-map.md) | Request-to-acceptance execution path and state transitions |
| [08-benchmark-audit.md](08-benchmark-audit.md) | Existing benchmark capability, gaps, measurement-foundation recommendation |
| [09-measurement-contract.md](09-measurement-contract.md) | Experiment identity, events, accounting, attribution, independence, retention |
| [10-evaluation-corpus.md](10-evaluation-corpus.md) | Task classes, candidate sources, pilot subset, contamination controls |
| [11-experimental-design.md](11-experimental-design.md) | Hypotheses, endpoints, decision rules, experiment register |
| [12-baseline-execution-plan.md](12-baseline-execution-plan.md) | Staged pilot execution, budget, verification, rollback |
| [13-skill-and-integration-assessment.md](13-skill-and-integration-assessment.md) | Preliminary JEV, SNAP, and TypeSafe AI assessment |
| [16-modernization-roadmap.md](16-modernization-roadmap.md) | Durable master todo, stage status, dependency graph, next actions |

The normative measurement specification is the OpenSpec change
`openspec/changes/measurement-foundation/` in this repository (validated
strict). The durable master todo is
[16-modernization-roadmap.md](16-modernization-roadmap.md). Documents 05
(decision ledger) and 14–15, 17–18 remain pending: they follow baseline
measurements and architecture selection rather than precede them.

## Checkpoint 1 report

### 1. Repository reconciliation findings

- **Verified:** the ecosystem is 14 inspected repositories plus 23 worktree
  entries of `agent-workflow` (see 00). Only `agent-workflow` is the core
  runtime; `agent-workflow-benchmark` and `agent-workflow-benchmark-results`
  are the evaluation infrastructure; `agent-workflow-comparative-eval` is an
  optional statistics/contracts library; `specgen-aw` and
  `agent-workflow-spec-contracts` are historical specification infrastructure;
  `agent-workflow-typesafe-ai` is a retired plugin; `jev-decision-support`,
  `subq.ai` (SNAP), and `typesafe-ai-implementation-skill` are skills;
  `codebase-memory-cli` and `herdr` are independent projects with shared
  concepts; `agent-workflow-lab-notebook` is the private historical record.
- **Verified:** `master` equals `origin/master` at `068ca99`. There are 93 local
  branches: 13 merged, 46 with zero unique commits (patch-equivalent), and 33
  with unique commits. There are 14 remote heads, one stale remote-tracking ref
  (`origin/fix/open-github-issues`), 23 worktrees, and 5 stashes.
- **Verified:** `fix/open-github-issues` (PR #91) is merged, yet its local
  branch still shows one non-equivalent commit; several remote branches whose
  PRs are marked merged also retain unique commits. A merged PR is not proof
  that the branch content is integrated.
- **Verified:** `agent-workflow-typesafe-ai` has 9 uncommitted changes;
  `jev-decision-support` has 3 (including untracked directories named after
  Python modules); `codebase-memory-cli` has 7. These are not authoritative
  state and were not modified.

### 2. Current execution architecture

`agent-workflow` is a durable, host-independent workflow authority:
`Workflow -> Task -> Agent Run -> Worker`. Deterministic code owns lifecycle,
contracts, worktrees, messaging, evidence, evaluation, review, and acceptance.
Workers (headless or external) are execution actors. Terminal layout is out of
scope. Details and module mapping are in 04 and 07.

### 3. Existing OpenSpec status

- **Verified:** OpenSpec 1.13.2 is installed, matching the qualified import
  surface. Agent-Workflow implements an OpenSpec import boundary in
  `src/agent_workflow/openspec_import.py` with acceptance and compatibility
  tests and a CI workflow.
- **Verified:** the SpecGen shared-contract path was retired in 0.13.0; the
  import produces `native-job/v2` with no SpecGen dependency.
- **Verified:** `openspec/` now exists in `agent-workflow` (OpenSpec 1.13.2)
  and hosts the validated `measurement-foundation` change. OpenSpec remains an
  upstream specification authority; this repository is also a spec host for
  the modernization work.

### 4. Existing benchmark capabilities

The benchmark harness (`agent-workflow-benchmark` 0.6.9) provides paired
treatment/control execution, sealed evidence, scoring contracts, timing and
token capture, visual capture, external target manifests, and
`codebase-memory` comparison mode. Published studies (Round 2, BM3–BM6) live in
`agent-workflow-benchmark-results`. Existing results are development evidence,
not a leaderboard: BM5 is a single eligible pair that used less time/tokens but
scored lower. See 08.

### 5. Obsolete or conflicting planning material

- Benchmark README compatibility badge was corrected to `>=0.13,<0.14`
  (benchmark PR #110 merged).
- Superseded plans were moved from `docs/internal/` to `docs/history/`;
  `SKILL_FIRST_SIMPLIFICATION_PLAN.md` is retained only as a 0.9-era record.
- Point-in-time audits now carry explicit historical banners.
- `docs/BM3_TYPESAFE_JEV_OPTIMIZATION_AUDIT.md` and
  `docs/SEMANTIC_DECISION_AUDIT.md` are point-in-time audits presented in the
  active docs tree.
- Codebase Memory reports 158 documentation mentions with 23 missing, 32
  below-threshold, and 33 ambiguous link targets.

The full classification and archival manifest are in 06.

### 6. Initial feature-value hypotheses (not findings)

These are prioritized for ablation. None is measured yet.

| Mechanism | Initial hypothesis | Why |
|---|---|---|
| Durable lifecycle + sealed evidence | Essential | Differentiator; hard to replace natively |
| Worktree/source provenance | Essential | Security/authority boundary |
| OpenSpec import | Likely beneficial, narrow | Planning traceability with no runtime dependency |
| SQLite projection | Likely beneficial | Rebuildable, read-only; low authority risk |
| Persistent messaging/steering | Potentially beneficial | Needed only for long/external runs |
| Multi-agent/orchestrator machinery | Unproven | Coordination cost may exceed benefit on small work |
| TypeSafe routing shadow | Unproven | Three routing decisions only; no outcome evidence |
| JEV skill | Unproven | Pilot evidence showed zero calls on six frozen tasks |
| SNAP skill | Unproven | No Agent-Workflow integration exists yet |
| Prompt packs (12) | Unproven | Token/instruction overhead versus reuse value |
| MCP server | Optional | Read-only convenience surface |
| Benchmark plugin | Development-time | Valuable but not runtime essential |

### 7. Missing instrumentation

- Per-stage/per-agent token attribution and retry/failed-attempt cost in a
  comparable form.
- Context transferred between agents and repeated discovery cost.
- Instrumentation overhead itself.
- A native-agent baseline arm with contemporary native capabilities and skills.
- JEV/SNAP arms in the benchmark harness.
- Statistical power/sample-size planning and paired uncertainty reporting.
- Reproducible pricing snapshots for cost.

Some provider-token normalization and execution metrics already exist
(`src/agent_workflow/metrics.py`, benchmark evidence); the gap is attribution
and experimental design, not raw capture.

### 8. Recommended measurement-foundation implementation (preliminary)

Use the existing benchmark repository and comparative-eval library; create one
OpenSpec change for the measurement contract before adding code. Start with a
small pilot corpus that includes a genuine native-agent baseline and one
orchestration-heavy task, add skill arms behind experimental configuration, and
keep the evaluator independent of the mechanism under test. Full proposal in 08
section "Measurement foundation".

### 9. Gate status

| Gate | Decision | Status (2026-12-12) |
|---|---|---|
| A | Branch/worktree dispositions | **Approved and partially executed.** 8 merged worktrees retired, 44 patch-equivalent branches deleted, 45 archive tags created, stale ref pruned. 5 merged branches kept because their worktrees are dirty; 2 patch-equivalent branches kept for worktrees; 33 unique branches tagged and pending review; 5 stashes untouched |
| A | Retire stale worktrees | Executed only for clean worktrees; dirty ones preserved |
| B | Feature-value hypotheses as ablation shortlist | **Approved** (used as the basis for the experiment register) |
| C | Measurement contract, corpus, configurations | **Approved; created.** `09`–`12` plus the validated OpenSpec change `measurement-foundation` |
| C | OpenSpec location | **Resolved:** `agent-workflow/openspec/` initialized with OpenSpec 1.13.2 |
| C | API credentials/budget | **Verified:** `SUBQ_API_KEY` present; TypeSafe key loads. One minimal live call per mechanism succeeded. Per-stage pilot cap still to be set |
| E | Documentation archival | **Approved and executed** (moves and banners, no deletion) |
| E | Implementation of architectural simplifications | **Pending.** No runtime change has been made |

No gate is bypassed by this package.
