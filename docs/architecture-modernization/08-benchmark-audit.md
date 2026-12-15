# 08 — Benchmark Audit

**Investigation date:** 2026-12-12
**Repositories:** `agent-workflow-benchmark` (`c9a3f55`, v0.6.9),
`agent-workflow-benchmark-results` (`b6f7b42`),
`agent-workflow-comparative-eval` (`83fd1ca`, 0.3.4).
**No new benchmark was run for this document.** Snapshot S0 (see README
"Snapshots"); later benchmark work is tracked in 16 and the OpenSpec tasks.

## What already exists

### Harness (`agent-workflow-benchmark`)

- Paired treatment/control execution against frozen task fixtures
  (`benchmarking/pairing.py`, `runner.py`, `treatments.py`).
- Sealed execution evidence and attestations (`execution_seal.py`).
- Machine scoring with explicit scoring contracts
  (`scoring.py`, `product_scoring.py`, `universal_scoring.py`).
- Timing/token metrics and provider accounting (`metrics.py`).
- Statistics and consolidation (`statistics.py`, `consolidation.py`).
- Visual capture and live review (`visual.py`, `live_review.py`,
  `review.py`, `code_review.py`).
- Adjudication surfaces (`adjudication_module.py`, `oracle_adjudication.py`,
  `inspect_adjudication.py`).
- Decision-study and Agentic-JEV study modules (v2–v6 plus SWE-manager
  studies), i.e. the project already contains infrastructure for evaluating
  semantic-decision mechanisms.
- External target preparation with pinned Git repositories
  (`targets.py`; packaged targets include Herdr and codebase-memory-cli).
- A neutral `--codebase-memory-mode none|mcp|cli` cohort switch injected
  identically into both arms.
- A plugin entry point (`agent_workflow.plugins`) so the harness runs through
  Agent-Workflow rather than beside it.

### Built-in suites

| Suite | Schema | Purpose |
|---|---|---|
| `priority-picker-v1` | `benchmark-spec/v1` | Historical frozen benchmark |
| `priority-picker-v2` | `benchmark-spec/v2` | Corrected scoring contract; preferred for new work |
| `priority-picker-fast-v1` | `benchmark-spec/v2` | Bounded repair/verification variant |

### Results (`agent-workflow-benchmark-results`)

Round 2, BM3, BM4, BM5, BM6 run material, a routing-semantic study, evaluator
assets, schemas, methodology, and finished software per arm.

Published paired observations (quoted from the results README; single pairs,
not generalized effects):

| Study | Machine score delta | Wall-time delta | Provider-token delta | Eligibility |
|---|---:|---:|---:|---|
| BM3 | +4.0 | +935.505 s | +2,345,986 | 0 eligible pairs (missing visual evidence) |
| BM4 | +6.5 | +428.667 s | +2,630,657 | 1 eligible pair |
| BM5 | -2.5 | -185.003 s | -235,308 | 1 eligible pair, 0 human-complete; awaiting review |

BM5 is the only study where Agent-Workflow used less time and fewer tokens, and
it scored lower. BM3/BM4 show Agent-Workflow consuming substantially more time
and tokens with a positive machine-score delta. None of these is a causal
estimate. Cost evidence is unavailable for BM5.

The routing-semantic study is reported complete with 120 cases (P3-verified)
for the three live TypeSafe routing seams. Its result is about routing
correctness/calibration, not about end-to-end workflow value.

## What is reusable

- The benchmark repository and its sealed-evidence model.
- The comparative-eval statistics library.
- Existing scoring contracts and historical results, which must not be
  rewritten.
- The external-target mechanism for realistic repository tasks.
- The `codebase-memory` neutral cohort mode.
- The Agentic-JEV study scaffolding as a starting point for JEV/SNAP
  comparisons, subject to independent review.

## Gaps for the modernization

| Gap | Evidence |
|---|---|
| Sample size: most paired studies are one pair | Results table: BM4/BM5 "1 eligible pair" |
| Real-executor evidence gate still open | `BKL-004` in `docs/BACKLOG.md` |
| No published power analysis or pre-registered thresholds | Not found in results/schema docs |
| No SNAP arm in the harness | Only JEV/TypeSafe modules exist |
| No genuine "native agent + relevant skills" baseline arm in published studies | Studies compare `structured-direct` vs Agent-Workflow variants |
| Per-stage attribution is limited | Metrics capture totals; context-transfer and retry attribution are not a published contract |
| Instrumentation overhead not measured | No evidence found |
| Pricing snapshot for cost is not a first-class contract | Provider cost fields exist; pricing provenance is incomplete |
| Benchmark documentation drift | README badge `>=0.12,<0.13` vs `pyproject` `>=0.13,<0.14` |
| CI validates an older benchmark revision | `Jenkinsfile` pin `a4b0b3e0…` described as 0.11.x-era |
| Benchmark depends on Agent-Workflow core | `agent-workflow-benchmark` requires `agent-workflow>=0.13,<0.14`; inverse of the desired independence |

The last item is an architectural tension: the mandate asks that measurement
remain useful if Agent-Workflow is rewritten, but the current harness is a
plugin of Agent-Workflow. The stable experimental contract must be defined so
the harness can drive other harnesses without importing Agent-Workflow
internals.

## Measurement foundation (preliminary recommendation; Gate C)

**Do not create a new benchmark repository.** Create one OpenSpec change that
defines the measurement contract, then implement it in the existing benchmark
project.

Minimum contract:

1. **Stable experiment identity:** task fixture digest, environment, execution
   configuration, permitted capabilities, expected artifacts, cost-accounting
   method, reproducibility metadata, and evaluator identity.
2. **Observable events:** run/task/agent/model-call/tool-call/state transition/
   retry/checkpoint/artifact/evaluation identifiers with parent-child links.
3. **Accounting:** input, output, cached, and reasoning tokens where available;
   absent categories reported as `unavailable`, never zero; tool/agent
   invocation counts; model/provider identity; pricing snapshot.
4. **Configurations:** native direct agent; native + skills (JEV, SNAP);
   current Agent-Workflow; minimal Agent-Workflow; single-mechanism ablations.
5. **Independence:** the mechanism under test is never the sole evaluator.
   Deterministic checks and artifact inspection come first; model judging is
   calibrated and blind where practical.
6. **Evidence retention:** immutable raw evidence plus a machine-readable index;
   historical results preserved unchanged.
7. **Acceptance criteria for the foundation itself:** a pilot run can
   attribute tokens and time to stages, compare two configurations on the same
   fixture, and reproduce its own report from stored evidence.

Corpus classes should start small and cover: a small task where orchestration
may be unnecessary; a medium implementation task; a multi-file change; a
durable/recovery task; a context-heavy task; a tool-failure task; and a
security-sensitive task. Expand only where results would change a decision.

## Budget note

Comparative model benchmarks are expensive and require an approved execution
budget. This audit recommends a pilot (small corpus, few configurations,
repeated only where nondeterminism matters) before any full campaign.
