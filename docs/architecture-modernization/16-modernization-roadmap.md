# 16 — Modernization Roadmap (durable todo)

**Status authority for this program.** This is the single durable todo list for
the architecture-modernization effort. It records what is done, what is next,
what is blocked, and which gate is required. It is not a substitute for
`docs/BACKLOG.md` for product work or for the OpenSpec change for normative
measurement requirements.

**Last updated:** 2026-12-13 (the change log contains later entries; this file is a record, not a single snapshot).

## Status legend

- `[x]` done and verified
- `[~]` in progress / partially done
- `[ ]` not started
- `[!]` blocked (reason named)
- `[?]` needs a decision

## Master todo

### Stage 0 — Repository and Git reconciliation

- [x] Discover repository topology (14 repositories, 23 worktrees at start)
- [x] Refresh Codebase Memory index for `agent-workflow` (8188 nodes / 23313 edges)
- [x] Enumerate local/remote branches, worktrees, stashes
- [x] Fetch remotes without modifying working trees
- [x] Reconcile `master` with `origin/master` (`068ca99`)
- [x] Record branch dispositions (Gate A)
- [x] Create 45 archive tags for unique branches
- [x] Prune stale `origin/fix/open-github-issues`
- [x] Retire 10 clean worktrees and delete merged/patch-equivalent branches
- [x] Triage 33 unique branches with deterministic evidence + JEV/SNAP
- [x] Record triage register (`evidence/branch-triage.json`)
- [!] Review 5 merged branches whose worktrees contain uncommitted changes
- [!] Inspect and dispose of 5 stashes (requires owner approval)
- [?] Review the one regression candidate (`impl/msg-005-ack-action-repair-r4`)
- [?] Review the 26 superseded/abandoned branches and delete after tag confirmation
- [?] Review the 6 historical-evidence branches and keep or archive

### Stage 1 — Documentation and specification reconciliation

- [x] Inventory planning material and classify documents
- [x] Move superseded plans to `docs/history/`
- [x] Add historical banners to point-in-time audits
- [x] Remove 0.9 plan from active-authority references (README, BACKLOG, skill)
- [x] Initialize OpenSpec 1.13.2 in `agent-workflow`
- [x] Create and strictly validate `measurement-foundation` OpenSpec change
- [ ] Repair documentation link rot (23 missing, 32 below threshold, 33 ambiguous)
- [ ] Verify or regenerate the three man pages
- [ ] Reconcile Jenkins benchmark pin (`a4b0b3e0…`, 0.11.x-era) with benchmark 0.6.9
- [x] Correct benchmark README compatibility badge (PR #110)
- [ ] Decide whether `docs/history/` stays in this repo or moves to the lab notebook

### Stage 2 — Measurement infrastructure (highest priority)

OpenSpec change: `openspec/changes/measurement-foundation/`.
Implementation repository: `agent-workflow-benchmark`.

- [x] Define experiment contract `experiment/v1` (docs 09)
- [~] Define event envelope and attribution model (docs 09/design)
- [x] Add `experiment/v1` JSON schema to the benchmark project (benchmark PR #111)
- [x] Add canonical experiment identity hashing + mutation tests (benchmark PR #111)
- [x] Add reproducibility metadata collection (benchmark PR #112)
- [x] Add event envelope schema and emission from the runner (schema, tree validation, aggregation in PR #111; runner emission and reproducibility metadata in PR #112)
- [x] Add token normalization without zero imputation (benchmark PR #111)
- [x] Add billed vs estimated cost with pricing snapshot (normalization in PR #111)
- [x] Derive aggregates only from the event tree (measurement aggregates and attribution are event-derived and verified to recompute in PR #112; the legacy arm/pair evidence projection is unchanged)
- [x] Add attribution reports by stage/agent/skill/integration (benchmark PR #112)
- [~] Record retry, failed-attempt, coordination, and context-transfer cost (retry and failed-attempt cost derived in PR #112; coordination and context-transfer are contract fields with no harness producer yet)
- [x] Measure and report instrumentation overhead (benchmark PR #112)
- [x] Add adapter interface (`prepare`, `execute`, `collect_events`) (benchmark PR #112)
- [~] Add Agent-Workflow adapter without private imports (phase execution is behind an injected `AgentWorkflowRuntime` contract in PR #112; the default binding still imports the runtime lifecycle modules until Agent-Workflow publishes a supported execution surface)
- [x] Add native direct-agent adapter (full native capabilities) (benchmark PR #112)
- [x] Add JEV adapter (validated builder/executor) (benchmark PR #112)
- [x] Add SNAP adapter (stdlib client) (benchmark PR #112)
- [x] Add offline tests for JEV/SNAP adapters (benchmark PR #112)
- [x] Record evaluator class/identity/configuration for every score (benchmark PR #112)
- [x] Add test rejecting self-evaluation as sole score (benchmark PR #112)
- [x] Add judge calibration + blinding where a model judge is used (benchmark PR #112)
- [x] Define and write evidence layout + manifest (benchmark PR #112)
- [ ] Add historical-immutability check for BM3–BM6
- [x] Add harness-independence test (contract, not private modules) (boundary checks in PR #112; the Agent-Workflow lifecycle binding stays confined to `phase_adapters.py`)

### Stage 3 — Baseline execution

- [x] Materialize pilot tasks P1–P6 (`10-evaluation-corpus.md`)
- [x] Freeze fixtures and record digests (`pilot-manifest.json`)
- [~] Predeclare thresholds/repetitions from pilot variance (paired SD ≈ 4.0 observed; confirmatory thresholds not frozen)
- [~] Execute the six-task pilot (P1–P6, three paired repetitions, `control_raw` vs `workflow_full`): 18 sealed pairs, 0 eligible, no composite or winner
- [!] Execute EXP-001 (NATIVE vs AW-CURRENT, P1–P3) at decision grade
- [!] Execute EXP-003 (durable/recovery, P4) at decision grade
- [!] Execute EXP-004/005 (JEV and SNAP arms, P2/P5/P6)
- [~] Recompute report from raw evidence (pilot report verified; confirmatory recompute pending)
- [!] Gate D review of baseline results

Pilot report: `agent-workflow-benchmark-results/mdf-1-pilot-20261213`.
Decision-grade baseline remains blocked on sealed visual capture, human review,
and an execution window.

### Stage 4 — Controlled ablations

- [ ] Select mechanisms from the feature-value shortlist based on Stage 3
- [ ] Run one-mechanism-at-a-time ablations
- [ ] Run native-replacement comparisons
- [ ] Record unfavorable/negative results
- [ ] Update mechanism value register

Blocked on: Stage 3 baseline.

### Stage 5 — Architectural consolidation

- [ ] Select target architecture from measured alternatives (Gate D)
- [ ] Write target OpenSpec changes with evidence references
- [ ] Implement approved simplifications (Gate E)
- [ ] Remove superseded implementation
- [ ] Preserve required deterministic guarantees
- [ ] Define sunset criteria for every retained orchestration mechanism

Blocked on: Stage 4 evidence and Gate D.

### Stage 6 — Compatibility and documentation cleanup

- [~] Archive historical planning material
- [ ] Remove obsolete commands, config, wrappers, duplicate validation
- [ ] Retire or update stale integrations after evidence
- [ ] Update README/architecture/operations to the final surface
- [ ] Remove superseded OpenSpec changes after archive

### Stage 7 — Final comparative evaluation

- [ ] Re-run the frozen corpus against the approved baseline and final system
- [ ] Verify methodology unchanged
- [ ] Report distributions, uncertainty, and limitations

Blocked on: Stage 5.

### Stage 8 — Publication and future development

- [ ] Publish evidence-backed architecture and roadmap
- [ ] Update OpenSpec capability specs
- [ ] Record remaining research questions
- [ ] Define future reassessment triggers (model/runtime changes)

## Stage summary

| Stage | Objective | Status | Gate |
|---|---|---|---|
| 0 | Clean repository/Git baseline | Done except owner-held worktrees/stashes | A |
| 1 | One documentation and specification authority | Mostly done; link repair pending | E |
| 2 | Implement and validate measurement | In progress | C/E |
| 3 | Establish baseline | Pilot complete (0 eligible pairs); decision-grade baseline blocked | D |
| 4 | Controlled ablations | Blocked | D |
| 5 | Consolidate architecture | Blocked | D/E |
| 6 | Cleanup and compatibility | Partially done | E |
| 7 | Final evaluation | Blocked | D |
| 8 | Publish and evolve | Blocked | — |

## Dependency graph

```mermaid
flowchart LR
  S0[Stage 0: repo/Git] --> S1[Stage 1: docs/OpenSpec]
  S1 --> S2[Stage 2: measurement]
  S2 --> S3[Stage 3: baseline]
  S3 --> S4[Stage 4: ablations]
  S4 --> S5[Stage 5: architecture]
  S5 --> S6[Stage 6: cleanup]
  S5 --> S7[Stage 7: final eval]
  S7 --> S8[Stage 8: publish]
  S6 --> S8
```

## Parallelizable work

While Stage 2 is implemented:

- Document link repair and man-page verification (Stage 1).
- Jenkins benchmark-pin investigation (Stage 1).
- Regression-candidate review (Stage 0).
- Prior-art research (Phase 4 deliverable `13`-adjacent work).
- Draft `05-decision-ledger.md`, `17-risk-register.md`, `18-open-questions.md`.

Not parallelizable without contamination: baseline runs before the measurement contract is validated.

## Next actions (in order)

1. Define a public Agent-Workflow execution contract for its phase adapter.
2. Add sealed visual capture and human review, and fix the visual-check gaps before a decision-grade run.
3. Predeclare confirmatory thresholds and repetitions from the pilot variance.
4. Merge PR #92 and benchmark PR #113 when reviewed.

## Change log

- 2026-12-12: created from the session plan; Stages 0–1 recorded complete,
  Stage 2 recorded in progress, OpenSpec measurement change validated.
- 2026-12-12: runner event emission and reproducibility metadata implemented
  in `agent-workflow-benchmark` (PR #112); OpenSpec tasks 1.2 and 2.2 checked.
- 2026-12-12: event-tree aggregates and stage/agent/skill/integration
  attribution added to the same benchmark PR; OpenSpec task 2.6 checked.
- 2026-12-12: adapter interface plus JEV/SNAP adapters and offline tests added
  to the same benchmark PR; OpenSpec tasks 3.1, 3.4–3.7 checked.
- 2026-12-12: phase execution moved behind native and Agent-Workflow harness
  adapters (`prepare`/`execute`/`collect_events`); OpenSpec task 3.3 checked.
  Task 3.2 remains partial because the Agent-Workflow adapter still imports the
  runtime lifecycle modules instead of a public execution contract.
- 2026-12-12: evidence layout/manifest writer and harness-independence boundary
  checks added; OpenSpec task 1.4 checked.
- 2026-12-12: evaluator identity, score provenance and per-subject independence
  checks added; OpenSpec tasks 4.1–4.3 checked.
- 2026-12-12: instrumentation overhead (event-capture time and storage) reported
  separately from task cost; OpenSpec task 2.8 checked.
- 2026-12-12: deterministic judge blinding with a commitment and calibration
  evidence with a declared agreement threshold; OpenSpec tasks 4.4–4.5 checked.
- 2026-12-12: retry and failed-attempt cost derived from the event tree, with
  coordination/context-transfer fields added to the contract. Task 2.7 remains
  partial until a harness emits those fields.
- 2026-12-12: stored measurement reports are verified to recompute from raw
  events before a run can finish; OpenSpec task 2.5 checked.
- 2026-12-12: offline pilot-contract validation covers experiment identity,
  study layout, adapter execution, event recording, aggregates/attribution,
  evaluator independence, report verification and manifest in one flow.
- 2026-12-12: the Agent-Workflow phase adapter now depends on an injected
  runtime contract (D11 in the OpenSpec design); the default binding remains
  the only module importing the runtime lifecycle API. Task 3.2 stays partial.
- 2026-12-12: all six pilot tasks executed as single-pair smokes (P1–P3,
  P4 recovery, P5 cbm workspace fix, P6 OpenSpec fixture). Every arm completed;
  P4 resumed after SIGKILL with no rewritten pair records; both P5 arms and both
  P6 arms passed their visible suites.
- 2026-12-13: the six smokes were sealed, machine-scored, consolidated and
  reported. Machine scores (control / workflow): P1 81/81, P2 77/80, P3 80/80,
  P4 79/78, P5 98/98, P6 96/96. No pair is composite-eligible without visual
  capture and human review, so these remain descriptive, not pilot results. P5
  was re-run after an evaluator bug was found; the first P5 score is invalid.
  The pair-state layout mismatch blocking consolidation is fixed in benchmark
  PR #113.
- 2026-12-12: first live P1 smoke (`priority-picker-fast-v1`, codex/gpt-6-luna,
  one pair, execution only) completed and its measurement log validated
  (31 events, 642,230 provider-reported tokens, instrumentation 0.11 s /
  12.7 KB). It exposed and fixed two benchmark defects: v1 run plans rejected
  by the scoring-identity schema, and benchmark-owned `.awb` files counted as
  scope violations. The run is not sealed or scored.
- 2026-12-12: pilot decisions recorded in doc 10 (executor `codex`/`gpt-6-luna`,
  one repetition to start, pre-approved budget, semantic arms on P2/P5/P6,
  publish results even if inconclusive, security task deferred). The P6
  OpenSpec fixture is authored and strictly validated.
- 2026-12-13: the six-task pilot completed three paired repetitions per task
  (18 sealed pairs). All pairs are ineligible for a composite (no sealed visual
  capture, no human review). Mean paired machine-score delta (workflow − control)
  is −0.39 (SD 3.99); the workflow arm averaged +41.2 s wall time and +125,462
  provider tokens per pair. P4 recovery was verified in both interruption
  repetitions with no duplicate or rewritten pair records. The post-hoc visual
  review (not sealed) found P2/P4 workflow UI page errors, three control-server
  `Decimal` crashes, and an unverified visual runtime. Report:
  `agent-workflow-benchmark-results/mdf-1-pilot-20261213`.
- 2026-12-14: the MDF-1 pilot report merged as results PR #12. Benchmark
  follow-up PRs opened: #114 executed-source provenance, #115 visual
  eligibility/check, #116 page-error diagnostics, #117 visual/DOM follow-ups;
  #113 pair-state layout merged.
- 2026-12-14: corpus expansion (pilot-v2 matrix plus the `security-boundary-v1`
  suite) and the MDF-1 visual review reconciliation opened as benchmark PRs
  #119 and #118. #115 conflicts with the merged #117 changes and needs a rebase
  before review.
- 2026-12-20: #113–#120 merged (including the post-merge digest/version
  hygiene), leaving the benchmark main suite green. LC-3 was materialized as
  `cbm-multihop-v1` (#121) and the remaining visual-harness follow-ups opened as
  #122. SNAP was used as an advisory input on the agents' open questions; its
  answers and the unresolved items are recorded in `docs/BACKLOG.md`.
- 2026-12-20: the first LC-3 real-arm smoke pair ran (`lc3-smoke-20261220`):
  both arms eligible at 98/100 with a zero score delta, so LC-3 is not yet a
  replacement for LC-1 (PR #123). The ui.download dialog/rank follow-ups opened
  as #124.
