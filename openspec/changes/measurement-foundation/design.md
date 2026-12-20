# Design: measurement foundation

## Context

Agent-Workflow is a durable workflow authority with an optional benchmark plugin. Existing benchmark studies are single-pair development observations (BM3–BM6), and the benchmark harness currently depends on Agent-Workflow as a Python package. The modernization needs evidence that can survive a substantial rewrite of the system being measured, and it needs to evaluate JEV and SNAP without letting either judge itself.

## Goals

1. One stable experimental contract, independent of Agent-Workflow internals.
2. Complete accounting with explicit `unavailable` values.
3. Attribution from run to stage to agent/skill/integration.
4. Honest baselines, including a full native agent.
5. Independent evaluation.
6. Reusable historical evidence.

## Non-goals

- Building a generic agent framework in the benchmark project.
- Re-running or rewriting BM3–BM6.
- Making JEV or SNAP a runtime dependency.
- Proving any mechanism's value in this change; this change builds the instrument.

## Decisions

### D1. The experiment contract is a data contract, not a runtime

A versioned JSON document (`experiment/v1`) describes:

```text
experiment_id, created_at, hypothesis_id
task: fixture_digest, source, requirements, expected_artifacts, hidden_oracle_ref
environment: os, arch, python, container_image_digest, network_policy
configuration: harness, harness_version, model, provider, executor,
               permitted_capabilities[], skills[], orchestration_mode,
               context_strategy, recovery_mode
evaluation: rubric_id, deterministic_checks[], judge_config, independence_class
accounting: method, pricing_snapshot, unavailable_fields[]
reproducibility: source_commits{}, tool_versions{}, prompts_digest,
                 seeds, execution_order
evidence: raw_path, index_path, retention_class
```

The harness executes the contract; it does not import Agent-Workflow private modules. An adapter implements one side of the contract for each harness (`agent-workflow`, `native`, `skill-assisted`).

### D2. Event envelope with parent-child links

Every observed event carries:

```text
event_id, parent_event_id, experiment_id, run_id, task_id,
agent_id, attempt, kind, started_at, ended_at, status,
model, provider, input_tokens, output_tokens, cached_input_tokens,
reasoning_tokens, cost_billed, cost_estimated, tool_name, error_class,
artifact_refs[]
```

`kind` is one of `run`, `task`, `agent`, `model_call`, `tool_call`,
`state_transition`, `retry`, `checkpoint`, `artifact`, `evaluation`.
The tree is the attribution authority; aggregate metrics are derived, never
hand-entered.

### D3. Accounting rules

- Absent token categories are `unavailable`, never `0`. A measured `0` stays `0`.
- Token counts are nonnegative integers; NaN, infinities, fractions, negatives
  and booleans are rejected.
- Category relationships are explicit per provider and model: whether cached
  input is included in input, whether reasoning is included in output, whether
  cache reads and writes are separate, or `unknown`. Nothing is added to a
  total across an `unknown` relationship.
- Provider-reported totals and locally derived totals are separate fields with
  a recorded method. A derived total names the categories it summed and the
  ones missing. A partial sum is labeled partial; it is never labeled billed,
  total or complete. If the provider total and the derived total disagree, the
  report shows both.
- Token counts and money are separate representations.
- Billed cost and estimated cost are distinct fields.
- Every estimate records the pricing snapshot (source, date, model ID).
- Cached and reasoning tokens are recorded when exposed.
- Retry and failed-attempt costs remain attached to the task, not discarded.
- Tool/model/agent invocation counts are recorded independently of tokens.
- Context transfer between agents is measured as bytes/tokens of the transferred
  payload.

### D4. Attribution

The report aggregates the event tree by stage, agent, skill, and integration.
Every attributed quantity carries a basis: `observed`, `derived`, `estimated`
or `unavailable`. A skill arm separates the invocation request/response, which
is usually observable as its own call, from skill instruction tokens and
interpretation cost, which usually are not: instructions travel inside a model
call that reports a single usage figure, and interpretation is part of the
agent's normal reasoning. Those two are recorded as `unavailable`, or as
`estimated` with the method named (for example a tokenizer count of the
instruction text), and are not shown with more precision than that method
supports. A token is counted in one place only; a skill's share is a view of
the call's tokens, not an addition to them. Coordination cost is the sum of non-productive
messages, repeated discovery, and waiting. A recovery mechanism is reported
separately in successful and interrupted runs so its expected value is visible.

### D5. Comparison configurations

| ID | Configuration |
|---|---|
| NATIVE | Native agent, native tools and planning |
| NATIVE-SKILLS | Native agent plus relevant skills (JEV/SNAP where applicable) |
| AW-CURRENT | Current Agent-Workflow |
| AW-MINIMAL | Smallest defensible Agent-Workflow |
| AW-ABLATE-* | Current minus one mechanism |
| AW-NATIVE-REPLACE | Agent-Workflow with a custom mechanism replaced by a native one |
| AW-SELECTED | Minimal Agent-Workflow plus the empirically preferred semantic mechanism |

All arms share task fixture, permissions, context sources, and evaluation. The
declared orchestration difference is the only treatment difference.

### D6. JEV and SNAP adapters

Both expose the same neutral request shape where possible:

```text
state (text/JSON), questions{name: {type: noul|choice|score,
instructions, criteria}}, model, timeout
```

- JEV adapter: uses the skill's validated builder/executor; preserves request
  hashes and revision fields.
- SNAP adapter: uses the stdlib client; preserves images, calibration output,
  and question limits.
- Mechanism-specific fields are recorded in a `mechanism` object rather than
  forced into the common shape.
- Neither adapter is allowed to score its own arm.

### D7. Evaluation independence

Order of preference:

1. Deterministic tests and requirement checks.
2. Artifact inspection against a rubric.
3. Calibrated model judge, blind to arm identity, with published prompt and
   calibration examples.
4. Human review for ambiguity.

Each score records its class and evaluator identity. The system under test may
not supply the only score of its contribution.

### D8. Instrumentation overhead

Run the same fixture with observation enabled and with a minimal observation
mode; report the delta in tokens, wall time, and storage. Overhead is a
reported cost, not hidden inside task cost.

### D9. Evidence layout

```text
<results-repo>/<study-id>/
  experiment.json
  raw/            # immutable streams, requests, responses
  index/          # derived event tree and aggregates
  report/
  MANIFEST.sha256
```

Historical study directories are never rewritten. A new study gets a new
identity.

### D10. Statistics

Paired comparison per task where possible. Report distributions, not just
means. With small samples, report effect direction and uncertainty rather than
significance claims. Thresholds and sample sizes are declared before runs
(`11-experimental-design.md`). Warm-cache and cold-cache results are separate.

### D11. The Agent-Workflow embedding contract is injected

The benchmark phase adapter depends on a narrow `AgentWorkflowRuntime`
contract (delegate, observe, terminate, run directory, evidence paths,
terminal statuses) instead of calling runtime modules directly. One default
binding imports the current Agent-Workflow modules; every other adapter path is
tested against a fake runtime. `agent_workflow.public_api` is the stable
host-facing read contract (message state, run summary, operator provenance),
while launch and termination are public CLI JSON contracts. Execution-metrics
evidence is not yet public, so the default binding remains an operator surface.
A fully public adapter requires Agent-Workflow to publish a supported execution
and evidence surface; until then the boundary test confines the imports to the
adapter binding.

### D12. Identity composition (open decision)

The review of the first benchmark implementation increment
(`agent-workflow-benchmark` PR #111) found that hashing the entire contract
includes `created_at` and evidence paths, which can prevent cross-machine
reproducibility. That PR did not make a decision. This design records the
structure and leaves the field assignment open:

- **Configuration identity:** what is being compared (harness, model, provider,
  capabilities, skills, orchestration, context and recovery settings,
  evaluation setup).
- **Experiment identity:** configuration identity plus task identity and
  repetition index (one task x one configuration x one repetition).
- **Run identity:** one execution by a harness, which may include a start
  timestamp, host class and storage location as provenance.

Open decision, to be settled with the benchmark repository before `experiment/v1`
is stabilized: whether `created_at`, `evidence.raw_path`, `evidence.index_path`
and other execution-local fields belong in any hash. Default position until
decided: they are excluded from configuration and experiment identity and
recorded as run provenance; the benchmark increment's current behavior
(whole-contract hash) is acknowledged as diverging from this and is not
treated as the stable contract. Separately, digests and source identities need
format validation, and fields that are not applicable are declared as such
rather than omitted.

### D13. Public/private evidence boundary

Studies and documents published in a public repository use the placeholder
`<workspace>/` for local roots and contain no hostnames, addresses, account
names, or credential locations. Detailed operational evidence (full paths,
per-worktree inventory, raw provider payloads) is kept in private storage and
referenced by manifest digest, not by location. This follows the convention
used by `agent-workflow-benchmark` PR #108.

### D14. Mechanism register

A table with one row per mechanism: mechanism, guarantee, cost, native
alternative, experiment, disposition. It lives in
`docs/architecture-modernization/mechanism-register.md`. Rows start as
`investigate`; a row changes only when an experiment result is cited.

### D15. Reuse and ordering

No parallel orchestration framework is built. Existing benchmark and
`inspect-ai`-based evidence and scaffolding are reused where they fit. Sequence:
first a small reproducible native versus current-runtime comparison on the
pilot corpus with the existing capture; only then expand instrumentation
(per-stage attribution, mechanism arms). The evaluator remains independent of
every mechanism under test.

## Alternatives considered

- **New benchmark repository:** rejected. It duplicates an existing harness and
  evidence archive.
- **Instrument only Agent-Workflow's benchmark plugin:** rejected. It cannot
  measure a native baseline or survive a core rewrite.
- **Use JEV/SNAP as judges:** rejected for self-evaluation; acceptable only as
  advice under an independent rubric.
- **Estimate unavailable tokens as zero:** rejected; it fabricates savings.

## Risks

| Risk | Mitigation |
|---|---|
| Contract becomes a second framework | Keep it data-only; adapters are thin |
| Small samples produce false confidence | Predeclare sample sizes and report uncertainty |
| Skill arms leak into each other | Fixed neutral state; mechanism-specific fields separated |
| Evaluator bias | Independence classes, blinding, calibration |
| Benchmark cost | Pilot first; expand only experiments that affect a decision |
| Historical evidence drift | Immutable study directories; manifest hashes |

## Rollout

1. Land the contract and schemas.
2. Implement event capture and accounting in the benchmark project.
3. Add the native adapter and validate against an existing suite.
4. Add JEV and SNAP adapters behind experimental configuration.
5. Run the pilot defined in `12-baseline-execution-plan.md`.
6. Only then expand the corpus.

## Open questions

- Which fields enter configuration, experiment and run identity (D12)?
- Which providers document the inclusion relationships between cached input,
  input, reasoning and output tokens, and where is that documented?

- Which existing benchmark module is the smallest host for the contract?
- Can the native adapter use the same sealed evidence path without importing
  Agent-Workflow internals?
- What is the minimum observation set that still supports attribution?
