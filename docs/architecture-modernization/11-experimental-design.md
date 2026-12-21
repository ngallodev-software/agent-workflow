# 11 — Experimental Design

**Status:** design approved for creation (Gate C). At the time of writing no
experiment had been run. The pilot described in 16 was later executed as
descriptive single-pair and three-repetition runs (not composite-eligible);
the `Status` column below was not updated for it and no confirmatory
experiment has been run. EXP-009 is the only entry marked complete, and it is
advisory (see 13).
Numeric margins are not fabricated: they were fixed from the MDF-1 pilot's
measured variance and frozen as MDF-004 on 2026-12-20 (see
[Confirmatory design (MDF-004)](#confirmatory-design-mdf-004-frozen-2026-12-20)
below) before any confirmatory run.

## Questions

The program answers one primary question and several mechanism questions:

**Primary:** For which task classes does Agent-Workflow produce a better
outcome per unit of total cost than a genuine native-agent baseline?

**Mechanism:** For each retained mechanism, does removing or replacing it change
outcome, cost, reliability, or complexity in a measurable way?

## Hypotheses

| ID | Hypothesis | Mechanism | Status |
|---|---|---|---|
| H1 | On small tasks, current Agent-Workflow does not improve success enough to justify its cost over NATIVE | Orchestration | Untested |
| H2 | On durable/recovery tasks, Agent-Workflow improves completion versus NATIVE | Durable lifecycle | Untested |
| H3 | AW-MINIMAL is non-inferior to AW-CURRENT at lower total cost | Orchestration layers | Untested |
| H4 | JEV improves bounded decision quality versus unassisted NATIVE at acceptable cost | JEV skill | Untested |
| H5 | SNAP is non-inferior to JEV on equivalent questions at equal or lower total cost | SNAP skill | Untested |
| H6 | TypeSafe routing changes no end-to-end outcome but adds cost | TypeSafe provider | Untested |
| H7 | Multi-agent orchestration helps parallel-friendly tasks and hurts tightly coupled ones | Hierarchy/delegation | Untested |
| H8 | Prompt packs reduce repeated instruction cost across runs | Prompt packs | Untested |
| H9 | Instrumentation overhead is small relative to task cost | Measurement itself | Untested |

## Endpoints

**Primary endpoint:** task success under a predeclared quality floor
(`success = all mandatory deterministic checks pass AND rubric score >= floor`).

**Secondary endpoints:** total billed tokens, estimated cost, wall time,
critical-path latency, retries, failed attempts, human intervention, recovery
success, artifact quality, maintainability, unnecessary modifications,
hallucinated claims, and mechanism complexity (components, commands,
configuration parameters, dependencies, template count).

**Expected cost per successful task:** total cost (including failed attempts and
retries) divided by successes. This prevents a cheap-but-failing configuration
from looking better.

Do not collapse endpoints into one arbitrary score; preserve the underlying
measurements.

## Quality floor

- Mandatory deterministic checks must all pass.
- The rubric must not be below the baseline beyond measurement uncertainty.
- A faster, cheaper arm that produces worse software is not an improvement.

The exact rubric and floor are defined per task in the benchmark scoring
contract. Model judges must be calibrated and blind to arm identity.

## Configurations

For the pilot: `NATIVE`, `AW-CURRENT`, `AW-MINIMAL`, and the applicable skill arms
(`NATIVE-SKILLS` with JEV or SNAP). Ablations are added only after the pilot
shows a mechanism worth isolating.

Capability differences between arms are documented in the experiment contract.
The native baseline receives the same task, tools, permissions, context sources,
and evaluation as the treatment.

## Pairing and repetition

- Each task is executed under every compared arm with the same fixture bytes.
- Runs are paired by task.
- Execution order is randomized or counterbalanced to reduce drift.
- Warm-cache and cold-cache results are separate strata.
- Setup cost is recorded separately from execution cost.
- The pilot uses one repetition per arm/task to estimate variance. Any decision
  claim requires at least three paired repetitions per task unless the effect is
  deterministic.

## Sample size

The pilot estimates variance. Confirmatory sample size is computed from the
pilot with a paired design and a power target, then frozen before the
confirmatory run. The frozen values are in the MDF-004 section below.

## Confirmatory design (MDF-004, frozen 2026-12-20)

This section is the predeclared confirmatory plan. Its thresholds are fixed
from the MDF-1 pilot (2026-12-13, 18 sealed pairs, 0 eligible; mean paired
machine-score delta −0.39, paired SD 3.99) and must not be chosen or changed
after seeing a confirmatory result. The pilot report is
`agent-workflow-benchmark-results/mdf-1-pilot-20261213`.

| Parameter | Frozen value | Basis |
|---|---|---|
| Target effect | **5 machine-score points** (paired, workflow − control) | Smallest effect worth acting on that is affordable: a 3-point effect would need ≈14 repetitions per task at the observed SD |
| Quality floor | **Composite eligibility requires machine ≥ 70 and human ≥ 60** (kept unchanged) | Existing per-task `composite` contract: weights 0.7 machine / 0.3 human, `minimum_machine_score` 70, `minimum_human_score` 60 |
| Repetitions | **6 paired repetitions per task** | Paired power calculation from the observed SD ≈ 3.99: two-sided α = 0.05, 80% power gives n ≈ 5.0 for a 5-point effect, rounded up to 6 for task heterogeneity and ineligible pairs; ≈14 would be needed for a 3-point effect |

**Power rationale.** For a paired comparison,
`n = (z_{0.975} + z_{0.8})² · σ² / δ²` with `σ = 3.99` and `δ = 5` gives
`7.85 · 15.92 / 25 ≈ 5.0`, so 6 repetitions is the conservative integer choice.
This uses the pooled SD and ignores task heterogeneity, missing provider usage,
and the eligibility gate, so it is a planning floor, not a guarantee. The same
formula gives ≈14 repetitions for a 3-point effect, which is why 5 points is the
declared target rather than 3.

**Task-set rule.** The confirmatory task set is drawn from the frozen
`pilot-v2` corpus matrix (`agent-workflow-benchmark/docs/CORPUS_MATRIX.md`,
`docs/corpus/pilot-v2-matrix.json`) and is recorded with task digests before the
run. A task is excluded if the pilot or matrix evidence shows saturation or no
discriminating margin - for example P5 (`p5-cbm-workspace-v1`), which scored
98/98 in every arm run, and any task at ceiling in both arms. Each included task
must have an eligible-pair path: sealed visual capture where the task has a
visual deliverable, and human review before any composite or winner claim. The
final task list is not itself frozen here; the freeze is this rule plus the
recorded digests of whichever tasks the rule selects.

**Decision rule.** A treatment effect on machine quality is established only if
the paired machine-score analysis over eligible pairs (all mandatory
deterministic checks pass) shows a 95% confidence lower bound at or above the
5-point target. A winner claim additionally requires the composite analysis
(machine ≥ 70, human ≥ 60) to clear the benchmark winner policy's 5-point
`minimum_composite_delta` with at least `minimum_eligible_pairs` (10) eligible
pairs. Otherwise the result is inconclusive and the mechanism is INVESTIGATE,
not REMOVE or RETAIN.

## Analysis

- Per-task paired deltas, with medians and full distributions.
- Bootstrap confidence intervals using `agent-workflow-comparative-eval`
  where applicable.
- Failures are reported as failures, not dropped.
- Report both absolute values and relative changes; never a percentage alone.
- Multiple comparisons across mechanisms are labeled exploratory unless
  pre-registered.
- No causal claim from an uncontrolled or single-pair comparison.

## Decision rules

A mechanism's disposition is chosen from:

| Disposition | Rule |
|---|---|
| RETAIN | Enforces a required guarantee, or reproducible improvement whose total cost is justified |
| SIMPLIFY | Same capability, unnecessary implementation complexity |
| REPLACE | Native/alternative mechanism is equivalent or superior at acceptable migration cost |
| MAKE OPTIONAL | Benefit only for some task classes; default activation is overhead |
| REMOVE | Duplicates, obsolete, harmful, or no measurable benefit |
| INVESTIGATE | Evidence insufficient; assign experiment, owner, deadline |

A cost reduction is decision-relevant only if it exceeds the measured
instrumentation overhead and run-to-run variance. A quality improvement is
decision-relevant only if it survives the quality floor and uncertainty
analysis.

## Experiment register

| ID | Hypothesis | Baseline | Alternative | Fixtures | Metrics | Acceptance | Budget | Status |
|---|---|---|---|---|---|---|---|---|
| EXP-001 | H1, H9 | NATIVE | AW-CURRENT | P1–P3 | success, cost, time, overhead | Descriptive pilot; no decision | Gate C cap | Planned |
| EXP-002 | H3 | AW-CURRENT | AW-MINIMAL | P1–P3 | success, cost, complexity | Non-inferiority after power analysis | Gate C cap | Blocked on EXP-001 |
| EXP-003 | H2 | NATIVE | AW-CURRENT | P4 | completion, recovery success, cost | Recovery advantage or removal case | Gate C cap | Planned |
| EXP-004 | H4 | NATIVE / NATIVE-SKILLS | JEV arm | P2, P5, P6 | decision quality, tokens, latency | Independent rubric; cost reported | API credits | Blocked on adapters |
| EXP-005 | H5 | JEV arm | SNAP arm | P2, P5, P6 | decision quality, cost, latency | Non-inferiority after analysis | API credits | Blocked on adapters |
| EXP-006 | H6 | deterministic routing | TypeSafe shadow | P2, P5 | outcome delta, routing cost | No outcome change for added cost → remove/optional | API credits | Needs review of 120-case study |
| EXP-007 | H7 | AW-MINIMAL | AW with hierarchy | Parallel-friendly and coupled fixtures | time, quality, coordination cost | Class-dependent result allowed | Gate C cap | Blocked on corpus |
| EXP-008 | H8 | prompt-pack task | inline equivalent | P2 | tokens, success | Cost reduction over repeated runs | Gate C cap | Blocked on pack selection |
| EXP-009 | H4, H5 | JEV | SNAP | 33 archived branches, identical state/questions | top-choice agreement, P(abandoned), correctness vs deterministic triage | Agreement and calibration recorded; no winner | 2 semantic calls | **Complete (single task, advisory only)** |

Each experiment records its identifier, hypothesis, mechanism, baseline,
alternative, controlled variables, fixtures, metrics, acceptance criteria,
budget, results, uncertainty, and the architectural decision it supports.

## Invalidation conditions

A recommendation is invalidated if:

- the native baseline lacked a capability the treatment had;
- the task was contaminated by a prior solution;
- the evaluator was not independent or not calibrated;
- instrumentation overhead rivaled the measured effect;
- the fixture or configuration differed between arms;
- a single lucky run is the only evidence;
- the result does not reproduce from stored evidence.

## JEV/SNAP-specific rules

- Same neutral state for equivalent questions; mechanism-specific fields kept
  separately.
- Fixed evidence and question order.
- Noul thresholds calibrated on labeled cases, not assumed at 0.5.
- Near-0.5 answers, low confidence, or high-cost mistakes are escalated, not
  treated as decisions.
- Neither mechanism judges its own contribution.
- External service cost and data-retention constraints are recorded.

## Open questions

- What quality floor is achievable per task without a model judge?
- Which tasks can be evaluated deterministically end to end?
- How many repetitions are affordable in the pilot?
