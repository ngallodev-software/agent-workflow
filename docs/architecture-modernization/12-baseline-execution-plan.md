# 12 — Baseline Execution Plan

**Status:** plan approved for creation (Gate C). This is the original plan;
the preconditions below were written at S0 and were not rewritten when the
pilot ran. See 16 for what was actually executed. A per-stage budget cap has
not been recorded; the plan's remaining stages stay blocked on it and on the
measurement-foundation implementation.

## Preconditions

- [ ] `measurement-foundation` OpenSpec change accepted and implemented in
      `agent-workflow-benchmark` (tasks 1–4).
- [ ] Pilot fixtures P1–P6 materialized and frozen (`10-evaluation-corpus.md`).
- [ ] Thresholds and repetition counts frozen (`11-experimental-design.md`).
- [ ] `SUBQ_API_KEY` present in the environment (verified present, never print it).
- [ ] TypeSafe credentials available to the executing environment
      (never print them; credential storage locations are not recorded in this public repository).
- [ ] JEV skill linked at the operator skill directory (done
      2026-12-12).
- [ ] Benchmark and comparative-eval revisions recorded.
- [ ] A new study directory reserved in the results repository.

## Study identity

New study only, for example `MDF-1-pilot-<UTC timestamp>`. BM3–BM6 directories
are read-only and must remain byte-identical.

## Stages

### Stage 0 — Freeze and record

Record: `agent-workflow` commit, benchmark commit, results commit,
comparative-eval version, skill commits, Python/tool versions, model/provider
identities, pricing snapshot. Write `experiment.json` skeletons.

### Stage 1 — Offline validation

- Schema validation and identity-mutation tests.
- Adapter dry-runs with no network:
  - SNAP: `python3 skills/subq-snap/scripts/subq_snap.py --template ... --state-file ... --dry-run`
  - JEV: `jev_decision.py ... --build-only`
- Synthetic event-tree aggregation test.
- Independence test (self-judging configuration rejected).
- Historical manifest check for BM3–BM6.

No model calls in this stage.

### Stage 2 — Materialize the pilot corpus

- Export the existing Priority Picker suites through the benchmark CLI.
- Prepare the external target manifest checkout.
- Prepare the recovery fixture and OpenSpec import fixture.
- Compute and record all digests.
- Run the no-op control check.

### Stage 3 — Native baseline (EXP-001 arm 1)

Execute P1–P3 under NATIVE with full native tools, planning, and subagents where
native. Record all events and artifacts.

### Stage 4 — Current Agent-Workflow (EXP-001 arm 2)

Execute the same fixtures under AW-CURRENT. Same permissions, context sources,
and evaluation.

### Stage 5 — Durable/recovery (EXP-003)

Execute P4 under NATIVE and AW-CURRENT. Include one deliberate interruption and
record recovery success, duplicate execution, and state integrity.

### Stage 6 — Semantic arms (EXP-004/005)

On P2, P5, and P6, execute:

- NATIVE (no skill);
- NATIVE + JEV;
- NATIVE + SNAP;
- AW + JEV and AW + SNAP only if the native comparison is inconclusive.

Use fixed neutral state and identical questions where the contracts allow.
Independent evaluator only.

### Stage 7 — Analysis

Recompute aggregates from raw events, produce the paired report, uncertainty
intervals, overhead report, and limitations. Verify every reported number from
stored evidence.

### Stage 8 — Decision review (Gate D)

Present results, alternatives, and recommended dispositions. No architecture is
selected in this plan.

## Commands

Exact commands do not exist yet because the contract implementation is a task
of the OpenSpec change. The plan requires that every command used is recorded in
the study manifest, with the harness revision, at execution time. Offline
commands available today are the SNAP dry-run and JEV build-only forms above.

## Budget policy

- Pilot spending is pre-approved by the project owner (2026-12-12). No fixed
  per-stage cap is required; the owner asked not to optimize for budget unless
  credits run out.
- Stop immediately if API credits are exhausted; do not substitute a different
  model or provider without recording it.
- Track spend per stage from provider evidence.
- No confirmatory campaign until the pilot report is accepted.

## Stop conditions

- Fixture digest mismatch or contamination detected.
- Evaluator not independent or not calibrated.
- Instrumentation overhead dominating the measurement.
- API credits exhausted.
- Evidence cannot be reproduced.
- Historical evidence would be modified (must never happen).

## Verification checklist

- [ ] Every number in the report recomputes from raw evidence.
- [ ] Native and AW arms share task, permissions, and evaluation.
- [ ] JEV/SNAP scores come from an independent evaluator.
- [ ] Overhead is reported separately.
- [ ] Failures and retries are included in cost.
- [ ] BM3–BM6 manifests unchanged.
- [ ] Limitations and negative results are preserved.

## Rollback

No Agent-Workflow runtime behavior changes. If the harness implementation is
defective, abandon the benchmark branch and keep the raw evidence with a
limitation note. Never rewrite a historical study.

## Deliverables

- `MDF-1` pilot report in the results repository.
- Updated experiment register with results and uncertainty.
- Gate D recommendation package (in this folder, later phase).
