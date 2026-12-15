# 09 — Measurement Contract

**Authority:** the OpenSpec change
`openspec/changes/measurement-foundation/` defines the normative requirements
(`specs/measurement-foundation/spec.md`) and design. This document explains the
contract for implementers and reviewers. If they disagree, the OpenSpec change
wins.

**Status (S1):** contract written and validated as an OpenSpec change;
implementation is partial and tracked in
`openspec/changes/measurement-foundation/tasks.md`. Open decisions are
recorded in the design (identity composition, accounting model details) and
are marked below.

## Definitions

| Term | Meaning |
|---|---|
| Configuration | What is compared: harness, model, capabilities, skills, orchestration, evaluation setup |
| Experiment | One task x one configuration x one repetition |
| Run | One execution of an experiment by a harness; may carry timestamps, host class, and storage location |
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
experiment_id            # canonical hash; see "Identity composition" below
created_at               # provenance; see "Identity composition" below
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

Canonicalization: JSON with sorted keys, no NaN, UTF-8.

### Identity composition (open decision)

Three identities are kept apart: configuration identity, experiment identity
(task x configuration x repetition), and run identity. Which fields enter each
hash is **an open decision**, recorded as D12 in the OpenSpec design. It must
be settled with `agent-workflow-benchmark` PR #111 before `experiment/v1` is
stabilized. That PR's current behavior hashes the whole contract, including
`created_at` and the evidence paths, so the same experiment run on another
machine would receive a different identity. The proposed default is that
timestamps and storage paths are run provenance and are not in the
configuration or experiment hash; this is not yet implemented or agreed.
Digest and source-identity formats are to be validated, and not-applicable
fields are declared rather than omitted.

## Event envelope

```text
event_id, parent_event_id
experiment_id, run_id, task_id, agent_id, attempt
kind
started_at, ended_at, status
model, provider
input_tokens, output_tokens, cached_input_tokens, cache_write_tokens,
reasoning_tokens, token_relationships, reported_total_tokens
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

Record input, output, cached input, cache-write, and reasoning tokens when the
provider exposes them. Counts are nonnegative integers. A category the provider
does not expose is `unavailable`; a reported `0` stays `0`.

Provider-reported totals and derived totals are different fields:

| Field | Meaning | Allowed label |
|---|---|---|
| `reported_total_tokens` | The provider's own total, when present | provider-reported |
| `derived_total_tokens` | Local sum with a recorded method, the categories summed, and the categories missing or of unknown relationship | derived; partial when any category is missing |

A partial sum is never called billed, total, or complete. If the two totals
disagree, both are shown.

Category relationships are recorded per provider and model, because providers
differ and the contract does not assume one convention:

| Relationship | Values | Consequence for a derived total |
|---|---|---|
| cached input vs input | included in input / additional to input / unknown | included: do not add again; additional: add; unknown: no derived total |
| reasoning vs output | included in output / additional / unknown | same rule |
| cache read vs cache write | separate counters and prices / combined / unknown | do not merge when prices differ |

Which relationship applies to a given provider is not asserted in this
document; it is recorded from that provider's documentation when an adapter is
written (open question in the design).

### Cost

- `cost_billed`: provider-reported. A cost computed from a partial token sum is
  never `cost_billed`.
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

Each attributed quantity has a basis: **observed** (reported for that event),
**derived** (computed from observed events by a stated rule), **estimated**
(model or assumption recorded), or **unavailable**. Do not state precision
beyond the basis, and count a token once.

For a skill arm, three costs are considered: skill instructions, invocation
request/response, and interpretation of the answer. Only the invocation
request/response is normally observable. Skill instructions are sent inside a
model call that reports one usage figure, and interpretation is part of the
agent's ordinary reasoning, so these two are recorded as `unavailable` or as
`estimated` with the method named (for example, a tokenizer count of the
instruction text), never as observed. The skill's share is a view of the
call's tokens and is not added on top of them. For a recovery mechanism,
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
- Model and provider identity: requested identity and the identity reported at run time, both recorded; pinned where the provider offers it.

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
- Identity test: mutate each identity-bearing field and expect a different identity; vary only run provenance and expect the same configuration and experiment identity (once D12 is settled).
- Accounting test: a missing reasoning-token field yields `unavailable`; a partial sum is labeled partial; non-integer, negative, and non-finite counts are rejected; a cached-input count included in input is not added twice.
- Attribution test: a synthetic event tree aggregates to known totals.
- Independence test: a self-judging configuration is rejected.
- Historical immutability test: manifest hashes of BM3–BM6 are unchanged.

## Non-goals

- A general agent framework.
- Proving a mechanism's value.
- Replacing existing benchmark suites.
- Making JEV or SNAP runtime dependencies.
