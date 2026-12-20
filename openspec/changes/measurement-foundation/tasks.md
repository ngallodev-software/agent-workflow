# Tasks: measurement foundation

## 1. Experiment contract

- [ ] 1.1 Add versioned `experiment/v1` JSON schema to the benchmark project.
- [x] 1.2 Add reproducibility metadata collection (source commits, tool versions, model/provider, seeds, execution order).
- [ ] 1.3 Add experiment identity hashing and a test that changed inputs change the identity.
- [x] 1.4 Add the evidence layout and manifest writer under the results repository contract.
- [ ] 1.5 Separate configuration, experiment and run identity, settle which fields enter each hash (design D12), and validate digest and source-identity formats.

## 2. Event capture and accounting

- [ ] 2.1 Add the event envelope schema with parent-child links.
- [x] 2.2 Emit run/task/agent/model-call/tool-call/state/retry/checkpoint/artifact/evaluation events from the benchmark runner.
- [ ] 2.3 Normalize provider usage without zero-imputing unavailable categories; require nonnegative integer counts; record category relationships (inclusive, exclusive, unknown), cache read/write, and keep provider-reported and derived totals separate (partial sums are never labeled billed).
- [ ] 2.4 Record billed and estimated cost separately with a pricing snapshot.
- [x] 2.5 Derive aggregate metrics only from the event tree.
- [x] 2.6 Add attribution reports by stage, agent, skill, and integration.
- [ ] 2.9 Label each attributed quantity observed, derived, estimated or unavailable; avoid double counting; mark skill instruction and interpretation cost unavailable or estimated.
- [ ] 2.7 Record retry, failed-attempt, coordination, and context-transfer cost.
- [x] 2.8 Measure and report instrumentation overhead.

## 3. Adapters

- [x] 3.1 Define the adapter interface (`prepare`, `execute`, `collect_events`).
- [ ] 3.2 Implement the Agent-Workflow adapter without importing private modules.
- [x] 3.3 Implement the native direct-agent adapter with full native tools and planning.
- [x] 3.4 Implement the JEV adapter using the skill's validated request builder/executor.
- [x] 3.5 Implement the SNAP adapter using the stdlib client.
- [x] 3.6 Preserve mechanism-specific fields in a `mechanism` object.
- [x] 3.7 Add offline tests for both semantic adapters (no live calls).
- [ ] 3.8 Record requested and resolved model identity for semantic mechanisms and pin where available; verify external service terms before sending private context.

## 4. Evaluation independence

- [x] 4.1 Classify every score as deterministic, rubric, model judge, or human.
- [x] 4.2 Record evaluator identity and configuration with each score.
- [x] 4.3 Add a test that rejects a configuration where the mechanism under test is the only evaluator.
- [x] 4.4 Calibrate any model judge against known examples and store the calibration evidence.
- [x] 4.5 Blind the judge to arm identity where practical.

## 5. Corpus and pilot

- [ ] 5.1 Materialize the pilot tasks in `10-evaluation-corpus.md`.
- [ ] 5.2 Freeze fixtures and record their digests.
- [ ] 5.3 Declare thresholds and sample sizes from `11-experimental-design.md`.
- [ ] 5.4 Execute the pilot in `12-baseline-execution-plan.md` after budget approval.
- [ ] 5.5 Produce the pilot report and verify it can be recomputed from stored evidence.

## 5a. Governance

- [ ] 5.6 Maintain the mechanism register (`docs/architecture-modernization/mechanism-register.md`).
- [ ] 5.7 Check published studies and documents for absolute local paths and private operational inventory.
- [ ] 5.8 Run the first small native versus current-runtime comparison before expanding instrumentation.

## 6. Acceptance

- [ ] 6.1 Reviewer recomputes every reported pilot number from raw evidence.
- [ ] 6.2 Native baseline and one orchestrated configuration appear in the same comparison.
- [ ] 6.3 JEV and SNAP arms have independent scores.
- [ ] 6.4 Instrumentation overhead is reported.
- [ ] 6.5 Historical BM3–BM6 evidence is byte-identical.
- [ ] 6.6 Archive this change only after all acceptance checks pass.
