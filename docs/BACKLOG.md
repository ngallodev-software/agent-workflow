# Backlog

This is the **only unfinished-work register** for Agent-Workflow. Completed implementation plans, phase reports, and handoff documents belong in source-control/release history rather than the active documentation tree. Completed identifiers are intentionally absent from the sections below.

Priorities are ordered within each section. An identifier retained here may also be referenced by a machine release policy or ADR. Historical architecture plans are preserved under [`docs/history/`](history/) as records, not active direction. This backlog is the sole status register.

## P0 — Release closeout blockers

### REL-003 — Accept clean-host compatibility evidence

Pin the intended support hosts/executor versions, execute the candidate matrix on clean hosts, seal the evidence references, and change the release compatibility status from `candidate` only when the evidence justifies a support claim.

## P1 — Release, evidence, and publication hardening

### WORKER-001 — Qualify headless public completion against isolated state

During OpenSpec execution qualification, a real prepared/started headless
fixture committed its scoped source change, then its public `agent finish`
subprocess exited 2 before completion. The runner sets worker `XDG_STATE_HOME`
to the control-bridge parent, while `worker_completion._context` reads the
launch contract and lifecycle from the configured host run root. The isolated
worker root contains no corresponding launch contract; the control bridge
currently handles progress/acknowledgement rather than finish.

Retain this as a separate headless worker-protocol issue. The OpenSpec gate uses
the existing external-worker protocol and does not change state isolation or
external-host architecture. Reproduce with a headless explicit Python worker
calling the advertised `agent finish`, retain its stderr, and qualify the
intended public completion route without granting workers host lifecycle
write authority or weakening isolation.

**Done when:** an actual headless worker can complete through the advertised
public protocol with passing command evidence, while host-owned state and
sealing/review/acceptance authority remain protected.

### HARD-010 — Reproducible dependency/supply-chain evidence

The committed dependency lock is currently direct-only. Add complete transitive resolution/hashes and the independent reproducibility plus authenticated signing/attestation policy required for a stronger release claim.

### HARD-006 / SUP-003 — Retention, export, and deletion policy

Define the final field-level retention/export/deletion rules for durable telemetry/evidence and any SQLite/offline-analysis export. The rebuildable index must not become a bypass around the authoritative retention policy.

### BKL-004 — Real-executor benchmark evidence gate

Complete the external/real-provider execution and acceptance evidence required before making non-synthetic benchmark claims. Preserve explicit `control_raw` versus `workflow_full` treatment identity and separate task/wrapper/effective-prompt digests.

### BKL-010 — Publication-grade visual runtime evidence

Produce the content-addressed browser image/runtime digest and verified font evidence required for publication-grade visual review. Development capture/sealing mechanics already exist; publication evidence must remain pinned and reproducible.

### BKL-011 — Re-author the agent-job small-task treatment-effect corpus

The retired `agent-job` repository contains a useful six-task human-run A/B suite that compared a competent plain prompt with a structured job/package prompt across: documentation correction, a small bugfix, a behavior-preserving refactor, test-only work, a scope-boundary stress case, and an intentionally ambiguous request.

Preserve the experimental question, not the legacy package format. Re-author these task classes against the current comparative benchmark contracts so they can measure whether Agent-Workflow discipline improves outcomes enough to justify its overhead on small work, where workflow friction matters most. Use current `control_raw` versus `workflow_full` treatment identity, pinned source/fixture/model/executor cohorts, sealed evidence, current scoring contracts, and current review policy.

Retain the strongest neutrality rules from the historical suite: do not reward structure by default; count operator/review friction as a real cost; allow control to be better; allow roughly-equal or inconclusive outcomes; and score from captured evidence rather than evaluator rhetoric. Historical task text, checkout-specific paths, Copilot-only assumptions, hand-maintained model selection, and free-form result templates are not authoritative inputs.

This corpus should also be usable as reusable prompt-pack/corpus-body benchmark data so ordinary implementation prompt packs can contribute comparable task-shape evidence without weakening benchmark isolation.

**Done when:** current versioned benchmark assets cover the six task classes (or a documented non-redundant subset), each task has frozen canonical input and deterministic/public evaluation where feasible, human reviewability/friction is recorded separately from quality, treatment leakage is prevented, and repeated real-executor runs can be consolidated under the existing comparative operating policy.


## P1 — Measurement foundation follow-ups (MDF-1)

The MDF-1 pilot (2026-12-13) ran 18 sealed pairs and proved the measurement path, but 0 pairs were eligible and no treatment effect was established. Report: `agent-workflow-benchmark-results/mdf-1-pilot-20261213` (results PR #12, merged 2026-12-14). These are proposed follow-ups from that evidence; existing entries remain authoritative.

**Status (2026-12-14):** pair-state layout #113 merged; provenance #114 merged; page-error diagnostics #116 and follow-ups #117 merged; visual review reconciliation #118 in review; corpus expansion #119 in review; visual eligibility #115 open and conflicting after #117 (needs rebase); results #12 merged; MDF-004 and ARCH-001/002 not started.

**Status (2026-12-20):** all of the above merged, plus #120 hygiene (corpus digests refreshed, version constants aligned; benchmark suite green); #121–#126 merged (benchmark `main` suite 468 passed). New work: LC-3 materialized as `cbm-multihop-v1` (#121) and the remaining visual-harness follow-ups (#122). Open questions recorded: LC-3 needs arm-run evidence before it replaces LC-1; its fixture is a documented subset of the target; the download check should close an open detail dialog before export and its failure detail should carry the observed ranks (SNAP advised both); and the confirmatory design (target effect, floor, repetitions, task set) should be predeclared before further comparative runs (SNAP 0.999). SNAP ranked an LC-3 pilot as the next corpus task (0.993).

**LC-3 pilot (2026-12-20):** `lc3-smoke-20261220`, one pair, both arms, `codex-cli`/`gpt-6-luna` high. Both arms eligible at **98/100**; control 356.8 s / 947,923 tokens, workflow 320.4 s / 757,017 tokens. Both lost the same 2 points on `scope.changed-paths` because the harness `.awb/` stage directory is counted as an added path. LC-3 is **not ready to replace LC-1**: the single pair is at ceiling with a zero delta and needs a multi-pair pilot with a separating margin. Run record in PR #123.

**Download follow-ups (PR #124):** dialog dismissal before export and rank detail in the failure line; full suite 461 passed. Remaining open: `product_scoring` still grants export credit from rows/json while `ranks_complete` is observation-only; dialog detection is attribute-based; the reload fallback loses in-page state.

**BKL-012 approved follow-ups (2026-12-14):** author LC-3 as a harder multi-hop retrieval task over the pinned `codebase-memory-cli` target; generate the AP-3 ambiguity-oracle task; re-author the six agent-job classes as modern fixtures; add reproducible tool-failure injection for TF-1/TF-2; promote `p6-openspec-v1` then `p5-cbm-workspace-v1` preserving digests; resolve non-visual eligibility via MDF-001.

**Follow-up progress (2026-12-20):** LC-3 is materialized as `cbm-multihop-v1` (#121) and AP-3 as `planning-under-ambiguity-v1` (#126, ambiguity-oracle decisions plus a bounded diff, 38 contracted checks). Both still need arm-run evidence before they can replace their simpler counterparts.

### MDF-001 — Make visual-capture eligibility and the visual check precise

Every MDF-1 pair was ineligible because `visual_capture` is a required guardrail, including P5/P6 where the UI is not the deliverable, and `ui.live-app` failed in all 22 post-hoc captures (mostly a benign 404 console error). Define when visual capture is required for eligibility, fix the check so a benign 404 is distinguishable from a page error, and record sealed visual capture in the run rather than relying on post-hoc review.

**Done when:** a benchmark without a visual deliverable can be eligible under a documented policy, a page error is distinguishable from a benign 404, and sealed visual evidence is present for benchmarks that require it.

### MDF-002 — Root-cause the P2/P4 workflow UI page error

In P2 r2/r3 and P4 r2/r3 the workflow arm threw `Cannot read properties of null (reading 'addEventListener')` and rendered zero backlog items; comparable control captures rendered six items. The same error appears in two control captures. The sealed machine score cannot see it because the visual dimension is zero when capture is missing.

**Done when:** the served revision and root cause are identified, the fix or treatment-quality finding is recorded, and the visual check would catch a recurrence.

### MDF-003 — Record the exact executed source revision and executor version

All MDF-1 runs record `agent-workflow-benchmark` at `c9a3f55` even though the sealed evidence contains later measurement-foundation work, and the executor version is `runtime-detected`. A `PYTHONPATH` override can change the executed code without changing the recorded revision.

**Done when:** reproducibility metadata records the executed working-tree revision and dirty state (or a content digest) plus the resolved executor version.

### MDF-004 — Predeclare the confirmatory design from pilot variance

The observed paired SD is ≈4.0 machine points; an indicative paired calculation needs ≈6 repetitions per task for a 5-point effect and ≈14 for 3 points. Fix the target effect, quality floor, repetitions and task set before the next comparative run.

**Status (2026-12-20): frozen** in [11-experimental-design.md](architecture-modernization/11-experimental-design.md#confirmatory-design-mdf-004-frozen-2026-12-20): target effect 5 machine-score points, composite floor machine ≥ 70 / human ≥ 60, 6 paired repetitions per task, and a task-set rule drawn from the pilot-v2 matrix that excludes saturated tasks such as P5. The final task list is selected by that rule and recorded with digests before the run.

**Done when:** a frozen confirmatory plan with a power rationale exists and no threshold is chosen after seeing the result.

### BKL-012 — Expand the comparative corpus across task classes

Four of the six MDF-1 tasks are priority-picker variants, and P1/P3/P5/P6 are near ceiling (P5 is 98/98 in every arm run). Extend the frozen corpus from existing assets and prior art rather than more variants of one app: small implementation, multi-file change, recovery/interruption, long-context retrieval, tool failure, ambiguous request, strict-specification/OpenSpec, and security boundary. Re-author the historical agent-job six-task suite (BKL-011) as one source.

**Done when:** a frozen task matrix covers the mechanism classes with at least one discriminating task per class, contamination controls, deterministic oracles where feasible, and a recorded human-review surface.

### ARCH-001 — Prompt-pack inventory and one-mechanism ablation

Twelve prompt packs are unproven and the workflow arm used ≈15% more provider tokens per pair. Inventory each pack's consumers and overlap, then run a one-mechanism-at-a-time ablation once MDF-001/MDF-004 allow eligible pairs.

**Done when:** each pack has a measured or documented disposition (RETAIN / SIMPLIFY / REMOVE) with its evidence.

### ARCH-002 — Confirm and simplify the SQLite projection to optional, rebuild-only

The SQLite projection is intended as a rebuildable read-only convenience, not a second authority or a deployment requirement.

**Done when:** Agent-Workflow runs with the projection disabled, rebuilds it from durable state, and documents it as optional.

The remaining Gate-B hypotheses (persistent messaging/steering, multi-agent/orchestration machinery, TypeSafe routing shadow, JEV and SNAP skills) stay INVESTIGATE until ablations can be eligible. Do not remove a mechanism on the strength of the MDF-1 pilot alone.


## P1 — Public integration contracts

### EXT-HOST-002 — Record authorized external Worker exit without fabricating process evidence

An external Worker can complete, publish a valid `agent task-complete` handoff,
and have its host-confirmed exit recorded by an operator, but the public
external-binding contract has no terminal-exit operation. `agent-run finalize`
therefore refuses the run because no AW-owned `process-result.json` exists.
External hosts must not fabricate a PID, return code, or process-result
artifact merely to satisfy that recovery path.

**Reproduction (2026-09-14):**

1. Prepare an external run, bind the host Worker, and call `start-external`.
2. Have the Worker commit its scoped change and publish a schema-valid
   `agent task-complete` handoff.
3. After the external Worker exits, run `agent-workflow agent-run finalize
   RUN_ID`.
4. Observe: `recovery finalization requires a durable process result or a
   confirmed dead orphan observation`; `terminate` and `interrupt` report
   that external worker lifecycle control is not configured.

**Evidence:** OSINT Suite runs `bella-lookout-slice-a-20260914`,
`bella-lookout-slice-a-redaction-20260914`, and
`bella-lookout-slice-b-20260914` had valid completion handoffs and no
AW-owned external process. The first two exposed recovery defects: an
authorized exit was classified as `executor_lost`, then recovery sealing
failed on duplicate projection fields/schema constraints. The local runtime
was patched only to continue the authorized work; those changes are not a
source-controlled Agent-Workflow fix.

**Required design:** add a narrow, authenticated/operator-authorized,
idempotent `external-exit` recording operation for a currently bound external
Worker generation. Record only host-observable terminal facts (for example,
completion reported and exit observed), not a fabricated PID, exit code, or
process result. It must reject stale generations, unbound/prepared runs,
already-sealed runs, and attempts to convert host observation into completion,
review, or acceptance. Recovery finalization may seal a run as `completed`
only when this durable exit record and a valid completion handoff both exist;
otherwise preserve the current refusal/failure behavior.

**Acceptance evidence:** integration tests cover the successful ordered path
`prepared -> bound -> running -> task-complete -> external-exit -> finalized
completed`, repeated exit-record idempotency, stale-generation rejection,
missing/invalid completion refusal, and the absence of any
`process-result.json` requirement for that successful external path. Tests
must also prove that external exit recording does not itself create
completion, review, or acceptance, and that sealed receipts/projections rebuild
without duplicate-keyword or schema failures.

**Implementation evidence (2026-09-14):** `8708d18` adds the generation-bound,
idempotent public operation and recovery path without process fabrication.
Focused invariant and CLI-product coverage passed; independent release
acceptance remains pending Jenkins evidence.

**2026-09-30 readiness update:** PR #51 / `f5a0aa4` also makes external
dispatch fail closed until the active generation has been bound and
`start-external` has recorded the run as running. The full GitHub Actions
matrix passed. The remaining work in this item is the independent external-host
CI-host/Jenkins acceptance exercise; no additional source implementation is
currently identified.

### TERM-001 — Retire external host terminals after terminal Agent Run state

Status remains open. The core implementation intentionally owns no external
terminal or process lifecycle (implementation boundary established); no
host-binding retirement signal has been implemented or independently reviewed,
and no host verification/acceptance evidence exists. A future implementation
must define a bounded, idempotent retirement signal based only on public
terminal status and cover stale PID/reuse safety, normal completion, failure,
interruption, and host restart without changing workflow authority.

**Evidence:** The 2026-08-29 execution runs `TASK-001-a3b4d261`, its retry,
and both review runs have terminal durable status with no live worker PID or
process group. The current core intentionally has no terminal-manager
dependency. The remaining visible background terminal is therefore a host
projection cleanup gap, not a surviving worker process.

### WATCH-001 — Repair watcher prompt-pack contract and independent evidence

The historical `agent-workflow-lifecycle-watch-20260829` prompt pack was
retired with the pre-0.8 pack scaffolding and is not recreated. The current
watcher integration tests are the authoritative evidence surface. Keep the
five-field NOTIFY-001 contract unless a separately approved versioned contract
supersedes it; a schema marker must not be added incidentally.

**Evidence:** `.agent-workflow-handoff/TASK-002-4d2253b8-review/result.json`,
`FINDINGS.md`, and `TASK-002-4d2253b8-final-review/result.json`.

**Current evidence (2026-09-08):** Current source preserves the canonical
exact five-field record and redacts the summary. The focused integration tests
name the live subprocess lifetime journey and the cursor-failure restart
journey directly. The latter forces a cursor-write failure after inbox
persistence, then verifies recovery and the allowed repeat notification while
the durable inbox remains singular. No historical selector/hash sidecar is
current or authoritative.

**Done when:** an independent current review and acceptance chain records the
focused tests and this revision; implementation evidence alone is not
acceptance.

### ORCH-REACT-001 — Watcher-driven deterministic workflow progression

Use the existing `orchestrator watch` process as the long-running driver that
replays durable child events, reconciles one explicitly bound workflow through
current workflow/scheduler authority, launches newly eligible work, and records
bounded durable `attention_required` evidence when no already-authorized
deterministic continuation exists. Do not add a second daemon or use LLM turns
as the clock that advances routine orchestration.

The workflow-aware path must bind an orchestrator explicitly to one workflow
run and canonical snapshot digest; it must not discover workflow authority by
scanning state directories. Inbox-only orchestrator registries remain valid.
Replay is at-least-once while workflow effects remain exactly-once through
authoritative workflow/Agent Run evidence and restart-safe reaction/cursor
handling.

The existing watcher notification callback remains advisory and may be invoked
only after durable attention evidence is committed. Callback failure cannot
roll back or authorize inbox, workflow, scheduler, review, or acceptance state.
No callback is required for deterministic progression.

**Decision:** [`DEC-009`](DECISIONS/DEC-009-WATCHER-DRIVEN-ORCHESTRATOR-PROGRESSION.md).

**Explicit non-goals:** Codex App Server wake/resume transport, generalized
host notification transport, a notification plugin framework, and Typesafe AI
decision augmentation. Those remain deferred until the deterministic
watcher/reactor path is proven.

**Done when:** a real end-to-end journey starts `orchestrator watch`, then
durably completes running node A after the watcher is already active, issues no
manual `react_once`, `workflow resume`, inbox import, status, or equivalent
tick, and observes dependent node B launch exactly once. Restart/replay must
not launch B twice. Acceptance also requires invalid completion to remain
non-progressing, inbox-only watch compatibility, durable attention before
advisory notification, callback-failure recovery, and preservation of distinct
completion/evaluation/review/acceptance gates.

### EXEC-001 — Make completed implementation evidence revision-bound

Status remains open pending independent review and acceptance. Completion
validation must reject a claimed completed implementation when its
changed files are not committed to a distinct revision, and delegated prompt
packs must instruct workers to commit before closeout. The first watcher task
and its retry demonstrate that schema-valid sidecars alone are insufficient.

**Evidence:** `TASK-001-a3b4d261` failed because changed files had no distinct
committed revision; `TASK-001-a3b4d261-retry1` failed due placeholder
completion criteria. Preserve those sealed failures as evidence rather than
rewriting them.

**Implementation evidence (2026-09-08):** Completion validation rejects both
observed failures, and transactional preparation rollback is implemented and
covered by focused tests. This is implementation evidence only; no independent
review or acceptance disposition is recorded yet. The original sealed failures
remain preserved evidence.

The transactional preparation requirement is:
`prepare()` writes run/handoff artifacts before it claims the name lease, and
can also leave an unusable `prepared` run if it fails after lifecycle
initialization but before runner creation. Add rollback for only invocation-
owned artifacts plus lease release, without altering intentional preflight
failure records or sealed runs.

### MCP-003 / HARD-007 — Authenticated, idempotent MCP mutation phase

The current MCP server remains local-stdio and read-only. Mutation work is blocked on authenticated principal semantics plus durable idempotency/replay-safe result mapping.

When authorized, bounded mutation tools may wrap existing application services for validation, worktree creation, Agent Run/workflow operations, and durable messaging. They must produce the same durable artifacts as CLI paths, preserve actor provenance, and never treat tool response delivery as steering acknowledgement. Network transport and destructive lifecycle/review operations require separate policy decisions.

## P2 — Optional host integration

### HERDR-001 — Separate Herdr plugin

Only after `ROLE-001`, `BIND-001`, and `API-001` stabilize, write and approve a separate Herdr plugin specification, then implement it as a one-way consumer of public Agent-Workflow contracts.

The plugin may own workspace/presentation, launching a prepared external worker, best-effort live delivery after persistence, focus/navigation, review presentation, and binding recovery. It must not become a core dependency, durable-message authority, review/acceptance authority, worktree-provenance authority, or source of Agent Run identity.

**2026-10-02 live Herdr launch friction — implementation still open:**
Three prepared interactive Codex GPT-6-Luna runs in Codebase Memory CLI were
successfully launched and observed working in Herdr panes `wC:p5`, `wC:p6`,
`wC:p7`. Each uses an independent worktree at base `51aa7a86`, an external
binding at generation 1, and correlated worker acknowledgement of initial
steering. This proves launch/delivery/acknowledgement for this host, not worker
completion, evaluation, review, acceptance or terminal retirement.

Observed friction to address in the separate host adapter/specification:

- **Caller context propagation:** the agent's shell tool had no `HERDR_ENV`,
  `HERDR_WORKSPACE_ID`, `HERDR_TAB_ID` or `HERDR_PANE_ID`, despite the user
  confirming Herdr and the live server showing this Codex session in `wC:p1`.
  An initial skill preflight therefore blocked launch. After explicit user
  correction, setting the flag and verifying current pane/process/cwd resolved
  it. Determine where the runtime drops context; a flag alone is not proof of
  ownership. Recover via verified host identity or report a precise mismatch,
  without silently selecting another client's focused pane.
- **Manual launch choreography:** the operator had to read native command argv,
  create shell panes, start/detect each named interactive agent, bind each run,
  record `start-external`, persist steering, submit prompts, report delivery,
  and inspect correlated acknowledgements in separate calls/custom temporary
  scripts. Provide one restart-safe host adapter operation consuming an already
  prepared contract and returning run/name/pane/generation/delivery references.
  Persist each stage so retry after any failure does not duplicate panes,
  workers or submitted prompts; preserve user focus and requested geometry.
- **Per-run permission intent:** installed Codex interactive defaults requested
  approvals (`on-request`) while the user explicitly authorized full permissions
  and `never`. A task-scoped copy of runtime configuration was needed before
  prepare so immutable argv recorded `danger-full-access` / `never`; global
  config was preserved. Provide explicit authorized per-run overrides with
  contract provenance, rather than post-prepare mutation or global edits.
- **Credential/configuration coupling:** prepare initially failed with
  `decision mode 'comparative' requires TYPESAFE_API_KEY in the runtime
  environment`, even with explicit executor/model and external interactive
  mode. Sourcing the authorized environment fixed it. Investigate whether this
  launch genuinely requires a semantic decision; do not assume a core defect
  without tracing policy. Surface the dependency before worktree/launch work,
  and support deterministic launch when policy permits. Secret availability
  in the controller must not imply availability in a new interactive pane.
- **State/provenance clarity:** `agent-run provenance` exposed `started_at`
  while external status was still `prepared`, `worker_alive` was null, and no
  Herdr worker had launched. `start-external` later supplied actual start
  evidence. Clarify preparation/process start/host activity in public views;
  no timestamps or host `working` badge may imply completion or acceptance.
- **Bidirectional synchronization:** initial and Jev follow-up steering needed
  manual persist -> Herdr prompt -> delivery report -> worker ack handling.
  Consume pending delivery through the active generation and correlate acks;
  recover after host restart, moved/closed panes, changed worker sessions and
  stale bindings. Collect bounded host observations/evidence references without
  fabricating process exits or making terminal-manager state authoritative.

The per-run JSON contracts correctly carried GPT-6-Luna and full permission
arguments; generation-bound binding/start and worker acknowledgements worked.
Reuse those public contracts rather than adding a competing lifecycle or
making Herdr a core dependency. Controller-created temporary scripts are launch
evidence/observed friction, not accepted product implementation.

**Closeout observation (2026-10-02):** both daemon/cache workers reported
successful `agent finish --result partial`, and valid current-SHA
`handoff/completion.json` existed, while the controller public summary remained
running with a blocked placeholder completion at the base SHA. After verified
Herdr pane closure, generation-bound `external-exit` and `finalize` correctly
sealed valid partial completion at `028a4bfb` / `fa5a180b` and closed assignments.
Clarify the interactive `finish` versus host-exit/finalization boundary so workers
cannot imply durable finalization from handoff publication alone. Preserve the
successful recovery path; partial completion must remain unevaluated/unaccepted.

**Acceptance for this follow-up:** the adapter/spec handles the three-worker
right-column journey with preserved focus and isolated worktrees; injected
failure/retry at every launch/delivery stage yields one binding/worker/prompt;
missing caller context and stale/moved pane identity fail safely or recover from
verified identity; authorized permissions and credential requirements are
visible before launch; delivered/unacknowledged/applied states remain distinct;
external completion/exit/review/acceptance retain their existing authority.
Require real-host evidence in addition to deterministic adapter tests. These
launches do not close `HERDR-001`, `EXT-HOST-002`, or `TERM-001`.

**Evidence:** Agent Runs `CBM-DAEMON-OWNERSHIP-20261002`,
`CBM-RESCRIPT-HANG-20261002`, `CBM-CACHE-STORES-20261002`; native launch contracts,
external binding/event journals and message-state in their run directories.
Host start/prompt/ack captures and assignment manifest:
`<state-root>/handoffs/CBM-THREE-VERTICALS-20261002/`.

## P2 — Upstream specification integration


### OPENSPEC-001 — Complete the qualified OpenSpec migration boundary

OpenSpec is the selected upstream planning/change authority. Agent-Workflow
should consume a narrow, version-qualified import surface rather than continue
growing a local SpecGen planning representation. The first implementation slice
merged in PR #49 and targets published OpenSpec 1.13.2, built-in
`spec-driven` v1, one local Git repository/change, strict CLI validation,
content-addressed source-specification import evidence, and Agent-Workflow-owned
`native-job/v2` / `job-binding/v2` execution contracts.

Merged PR #66 adds real Phase-0 execution qualification for an imported v2 job through
source-only implementation, public worker completion with passing acceptance
command evidence, sealing, host review, and host acceptance. OpenSpec is
replaced with a fail-fast guard after import and receives no execution-time
calls; `specgen_contracts` is absent. Sealing validates v2 bindings as well
as legacy v1 bindings. The single-task Phase-0 import/execution qualification
is complete. Merged PR #73 / issue #72 extends that qualification to two
pending tasks with separate exact-revision worktrees and independent
sealed/accepted runs, using the existing shared host policy. PR #75 adds
host-owned deterministic integration and combined-result acceptance; PR #77
makes patch collection fail closed while preserving historical seals.

OPENSPEC-004 adds an explicit host-owned dependency plan and sequential
preparation/accepted-prefix advancement using the existing Agent Run lifecycle.
The real 1.13.2 gate now qualifies three dependent tasks, accurate sealed patches,
separate combined acceptance, and archived replay with original Git storage
unavailable. Planning/import/native-job contracts stay frozen; advanced
execution authority is separate. Zero post-import OpenSpec calls and absence
of SpecGen contracts remain real-upstream qualification requirements.
Automatic reserved-run replacement, repair of interrupted/rejected integration
attempts, multi-commit tasks and autonomous scheduling remain unsupported;
none is required to freeze or retire legacy compatibility by implication.
See `OPENSPEC_INTEGRATION.md` for the qualified boundary and limitations.
The remaining migration work is the legacy-authoring compatibility and
shared-contract retirement boundary below.

Remaining migration work: inventory and migrate or explicitly freeze legacy
SpecGen authoring consumers and supported v1 jobs, approve that compatibility
boundary, and separately qualify removal of the mandatory shared-contract
dependency while preserving v1 support and sealed historical evidence.
OPENSPEC-001 remains open; execution qualification alone does not satisfy all
of its Done-when conditions.

Keep planning authority and execution authority separate: OpenSpec owns planning
state; Agent-Workflow owns launch, scope, evidence, evaluation, independent
review, acceptance, and sealed historical receipts. Legacy `native-job/v1`
and SpecGen-derived historical runs remain readable compatibility evidence and
must not be rewritten.

**Done when:** the Phase-0 import path is independently reviewed and accepted;
the real compatibility gate passes against the pinned published OpenSpec
release with the legacy SpecGen contract package absent; new OpenSpec-backed
runs no longer require SpecGen planning authority; and the remaining SpecGen
compatibility surface is explicitly frozen or retired without changing sealed
historical evidence. Custom OpenSpec schemas/stores and multi-repository
planning remain out of scope until separately justified.

### OPENSPEC-003 — Qualify host integration of independent task results

Issue #74 adds a bounded host `worktree integrate` operation over two sealed,
accepted OpenSpec v2 single-commit results from the same frozen import. It uses
existing task lifecycle authority, an isolated detached worktree, ordered Git
cherry-picks, fresh explicit combined-result checks, and a content-addressed
host decision receipt with archived input seals and replay bundles. Independent
task acceptance does not imply integrated acceptance. See
`OPENSPEC_INTEGRATION.md` for the interface, rollback, replay and retained limits.

Implementation qualification is recorded in the associated PR; independent
review and acceptance remain pending. This does not close OPENSPEC-001's legacy
compatibility/retirement work, WORKER-001, or REL-003. Dependent rebasing,
multi-commit integration and autonomous scheduling remain outside this issue.

### TYPE-001 — Expand TypeSafe only at proven semantic seams

**Status:** built-in routing provider integrated; future seams remain evidence-gated

Current comparative coverage is intentionally limited to registered runtime semantic decisions with deterministic authority preserved. Future candidates are evidence-support assessment, bounded failure classification when deterministic categories are insufficient, remediation-strategy advice over an allowed finite set, and planner/decomposition selection where a deterministic fallback and real consumer exist.

Treat additive semantic evidence separately from comparative replacement: a useful TypeSafe question does not need a fake equivalent deterministic score, but it does need an existing deterministic authority/fallback path, bounded projected state, an explicit consumer, uncertainty handling, and a receipt explaining provider failure or policy rejection. Keep lifecycle ownership, leases, duplicate prevention, executor/process facts, authorization, state transitions, evidence existence, and acceptance authority deterministic-only.

**Done when:** each promoted seam has a versioned question set, reachable production boundary, deterministic fallback/authority path, shadow evaluation evidence, explicit policy, and regression coverage preventing silent bypass.

**Checkpoint mechanism work (2026-10-01):** [DEC-010](DECISIONS/DEC-010-SEMANTIC-DECISION-CHECKPOINT.md) records the provider-neutral semantic checkpoint direction after the Agentic-Jev manager self-gating finding. The first mechanism seam is `implementation.proposal_selection/v1`: DecisionDraft -> neutral evidence projection -> semantic evidence -> mandatory reconciliation -> DecisionResolution. Phase 1 is intentionally a pure checkpoint prototype; production workflow-node gating, replay on the six known manager cases, and any disjoint preregistered effectiveness cohort remain separate later phases. LangGraph and Temporal are deferred because they would duplicate current Agent-Workflow durability/state authority for this seam.

TypeSafe packaging simplification completed in the integrated 0.11.x source: the Agent-Workflow-specific external plugin is retired in favor of a lazy optional built-in provider using official SDK primitives. Historical comparative schema namespaces remain readable only for compatibility.
