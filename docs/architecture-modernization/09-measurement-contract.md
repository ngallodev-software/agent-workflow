# 09 — Measurement Contract

**Authority:** the OpenSpec change
`openspec/changes/measurement-foundation/` defines the normative requirements
(`specs/measurement-foundation/spec.md`) and design. This document explains the
contract for implementers and reviewers. If they disagree, the OpenSpec change
wins.

**Status:** approved for creation (Gate C), not yet implemented.

## Definitions

| Term | Meaning |
|---|---|
| Experiment | One task x one configuration x one repetition, identified by a contract hash |
| Run | One execution of an experiment by a harness |
| Task | The frozen fixture and requirements |
| Agent | A model-driven actor inside a run |
| Attempt | One try of a task; retries create new attempts under the same task |
| Stage | A named phase (plan, implement, verify, repair, analyze, review, seal) |
| Mechanism | A capability under evaluation (orchestration, skill, integration, recovery, ...) |
| Arm | A configuration in a comparison |
| Productive work | Work that changes the deliverable or required evidence |
| Overhead | Coordination, repeated discovery, validation, routing, waiting, retries, failed attempts |

## Experiment identity (`experiment/v1`)

Required fields:

```text
experiment_id            # canonical hash of the contract below
created_at
hypothesis_id
task.fixture_digest      # SHA-256 of the immutable task tree
task.source              # benchmark suite / external target / repo
task.requirements_digest
task.expected_artifacts
task.oracle_ref          # hidden reference, never exposed to the agent
environment.os, arch, python, container_image_digest, network_policy
configuration.harness, harness_version
configuration.model, provider, executor
configuration.permitted_capabilities[]
configuration.skills[]
configuration.orchestration_mode
configuration.context_strategy
configuration.recovery_mode
evaluation.rubric_id, deterministic_checks[], judge_config, independence_class
accounting.method, pricing_snapshot, unavailable_fields[]
reproducibility.source_commits{}, tool_versions{}, prompts_digest, seeds,
                execution_order
evidence.raw_path, index_path, retention_class
```

Canonicalization: JSON with sorted keys, no NaN, UTF-8. Two contracts with any
different field have different `experiment_id`.

## Event envelope

```text
event_id, parent_event_id
experiment_id, run_id, task_id, agent_id, attempt
kind
started_at, ended_at, status
model, provider
input_tokens, output_tokens, cached_input_tokens, reasoning_tokens
cost_billed, cost_estimated, currency
tool_name, error_class
artifact_refs[]
```

Rules:

- `event_id` is unique and immutable; `parent_event_id` forms a tree rooted at
  the run.
- Kinds: `run`, `task`, `agent`, `model_call`, `tool_call`, `state_transition`,
  `retry`, `checkpoint`, `artifact`, `evaluation`.
- Aggregates are derived from the tree; no hand-entered totals.
- An event that cannot be measured records `unavailable`, not `0`.
- Events contain no secrets, raw prompts beyond the retention class, credentials,
  or unrestricted provider payloads.

## Accounting rules

### Tokens

Record input, output, cached input, and reasoning tokens when exposed. Report
`unavailable` otherwise. Total billed tokens are the provider's total where
available, otherwise the sum of measured categories with the method recorded.

### Cost

- `cost_billed`: provider-reported.
- `cost_estimated`: locally computed, with `pricing_snapshot` naming source,
  date, model, and provider.
- Missing cost is `unavailable`, never `0`.
- External service costs (e.g. a semantic API) are recorded in the same
  currency and labeled as token-based or per-call.

### Time

Record end-to-end elapsed, time to first meaningful action, time to first useful
artifact, model latency, tool latency, planning, context acquisition,
validation, recovery, critical path, and idle time. Timestamps are monotonic
where durations are computed; wall-clock is retained for provenance.

### Calls

Record model calls, tool calls, agent invocations, retries, and context
transfers (payload tokens or bytes).

## Attribution

The report aggregates the event tree by:

- stage;
- agent;
- skill;
- integration;
- productive work versus overhead;
- first attempt versus retry;
- successful versus interrupted runs (for recovery value).

For a skill arm, three costs are separated: skill instructions, invocation
request/response, and interpretation of the answer. For a recovery mechanism,
report both the overhead in successful runs and the savings in interrupted runs;
expected value is evaluated over the corpus, not one run.

## Configuration matrix

| ID | Harness | Orchestration | Skills | Purpose |
|---|---|---|---|---|
| NATIVE | native agent | native | none | Genuine direct baseline |
| NATIVE-SKILLS | native agent | native | JEV or SNAP | Skill value without AW |
| AW-CURRENT | Agent-Workflow | full | as configured | Current system |
| AW-MINIMAL | Agent-Workflow | minimal kernel | none | Smallest defensible AW |
| AW-ABLATE-X | Agent-Workflow | current minus X | as configured | Mechanism attribution |
| AW-NATIVE-REPLACE | Agent-Workflow | X replaced natively | as configured | Native replacement |
| AW-SELECTED | Agent-Workflow | minimal + preferred | one | Proposed future |

Every arm shares the task, permissions, context sources, and evaluation.
Document any unavoidable capability difference.

## Evaluation independence

Score classes, in order of preference:

1. **Deterministic** — tests, requirement checks, static invariants.
2. **Rubric** — artifact inspection against explicit criteria.
3. **Model judge** — calibrated, blind to arm identity, prompt published.
4. **Human review** — for ambiguous or subjective outcomes.

Each score records its class, evaluator identity, model/prompt, and calibration
evidence. A mechanism under test may not supply the only score of its own
contribution.

## Instrumentation overhead

Measure the same fixture with full observation and with minimal observation.
Report the delta in tokens, wall time, and storage separately from task cost.
If overhead exceeds a predeclared fraction of task cost, reduce observation or
justify it.

## Evidence retention

```text
<results-repo>/<study-id>/
  experiment.json
  raw/
  index/events.jsonl
  index/aggregates.json
  report/
  MANIFEST.sha256
```

Raw evidence is immutable. Historical studies (BM3–BM6 and others) are never
rewritten. Retention class is recorded in the manifest.

## Reproducibility metadata

- Source commits for every harness, skill, and integration.
- Tool versions (Python, provider CLIs, benchmark, comparative-eval).
- Prompt digests, seeds, execution order, host identity class.
- Model and provider identity as reported at run time.

## Acceptance criteria

The foundation is accepted only when:

1. a pilot can attribute tokens and time to stages;
2. two configurations can be compared on the same fixture;
3. the report can be recomputed from raw evidence;
4. the evaluator is demonstrably independent of the mechanism under test;
5. the native baseline and one orchestrated configuration appear in the same
   comparison;
6. JEV and SNAP arms have independent scores;
7. instrumentation overhead is reported;
8. BM3–BM6 evidence is byte-identical.

## Conformance checks

- Schema validation for `experiment/v1` and the event envelope.
- Identity test: mutate each field, expect a different `experiment_id`.
- Accounting test: a missing reasoning-token field yields `unavailable`.
- Attribution test: a synthetic event tree aggregates to known totals.
- Independence test: a self-judging configuration is rejected.
- Historical immutability test: manifest hashes of BM3–BM6 are unchanged.

## Non-goals

- A general agent framework.
- Proving a mechanism's value.
- Replacing existing benchmark suites.
- Making JEV or SNAP runtime dependencies.
