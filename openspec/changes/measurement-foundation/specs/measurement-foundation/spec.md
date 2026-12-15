# Measurement foundation requirements

## ADDED Requirements

### Requirement: stable experiment identity
Every experiment SHALL record an identity sufficient to reproduce it: task fixture digest, environment, execution configuration, permitted capabilities, expected outputs, cost-accounting method, evaluator identity, source revisions, model and provider identities, tool versions, and configuration.

The contract SHALL distinguish three identities and SHALL declare, per contract version, which fields enter each: a configuration identity (what is being compared), an experiment identity (one task, one configuration, one repetition), and a run identity (one execution by a harness). Fields that vary between executions of the same experiment, such as creation timestamps, host-local storage paths, and run identifiers, SHALL NOT be silently included in a configuration or experiment identity; whether they enter any hash is an explicit, recorded decision (see design D12).

#### Scenario: reproducing a reported comparison
- **WHEN** an experiment result is published
- **THEN** the recorded identity resolves every input needed to re-execute the same task and configuration
- **AND** a changed input produces a different configuration or experiment identity.

#### Scenario: same experiment executed on another machine
- **WHEN** the same task, configuration, and repetition are executed twice on different hosts
- **THEN** the two executions have distinct run identities
- **AND** their configuration and experiment identities are equal unless a field the contract declares identity-bearing differs.

### Requirement: observable event stream
The harness SHALL capture execution events with stable identifiers for run, task, agent, model call, tool call, state transition, retry, checkpoint, artifact, and evaluation result, preserving parent-child relationships.

#### Scenario: attributing a retry
- **WHEN** a task retries after a failure
- **THEN** each attempt and its cost appear as a child of the same task
- **AND** retry cost is distinguishable from first-attempt cost.

### Requirement: token accounting without zero imputation
Token accounting SHALL record input, output, cached input, cache-write, and reasoning tokens where the provider exposes them, and SHALL report an unavailable category as `unavailable`, never as zero. A measured zero SHALL remain zero.

Token counts SHALL be nonnegative integers. Values that are non-finite, fractional, negative, or boolean SHALL be rejected, not coerced.

#### Scenario: provider omits reasoning tokens
- **WHEN** a provider response contains no reasoning-token field
- **THEN** the recorded reasoning-token value is `unavailable`
- **AND** no total is labeled complete or billed on the basis of the remaining fields.

#### Scenario: measured zero
- **WHEN** a provider reports a category as `0`
- **THEN** the record keeps `0` and distinguishes it from `unavailable`.

### Requirement: token category relationships
For each provider and model, the accounting record SHALL state how token categories relate: whether cached input is included in or additional to input, whether reasoning is included in or additional to output, whether cache reads and cache writes are priced and counted separately, or whether the relationship is unknown. A relationship that the provider does not document SHALL be recorded as `unknown`, not assumed.

#### Scenario: inclusive cache accounting
- **WHEN** a provider documents cached input as a subset of input
- **THEN** a derived total SHALL NOT add cached input to input again.

#### Scenario: unknown relationship
- **WHEN** the relationship between two categories is `unknown`
- **THEN** no derived total that depends on it is produced
- **AND** the raw category values are preserved as reported.

### Requirement: provider-reported and derived totals
Provider-reported totals and locally derived totals SHALL be stored as separate fields, each with its method. A derived total SHALL record which categories it summed and which were unavailable or of unknown relationship. A partial sum SHALL NOT be labeled billed, total, or complete.

#### Scenario: partial data
- **WHEN** some categories are `unavailable`
- **THEN** a derived value, if produced, is labeled partial with the missing categories listed
- **AND** it is not used as a billed figure.

#### Scenario: provider total present
- **WHEN** the provider reports a total
- **THEN** the report presents it as provider-reported
- **AND** any locally derived total is shown separately, and a disagreement between the two is surfaced rather than reconciled silently.

### Requirement: cost accounting with pricing provenance
Cost accounting SHALL distinguish provider-billed cost from locally estimated cost and SHALL record the model, provider, and pricing snapshot used for any estimate. Monetary values SHALL be represented separately from token counts.

#### Scenario: estimated cost
- **WHEN** a run's cost is computed locally
- **THEN** the record names the pricing source and date
- **AND** it is labeled estimated, not billed.

### Requirement: mechanism attribution
The harness SHALL support attributing tokens, time, and calls to specific stages, agents, skills, and integrations, including repeated context acquisition, validation, routing, coordination, recovery, and failed work.

Each attributed quantity SHALL carry a basis of `observed` (directly reported for that event), `derived` (computed from observed events by a stated rule), `estimated` (computed from a model or assumption, with the assumption recorded), or `unavailable`. Estimated and derived quantities SHALL NOT be presented with more precision than their inputs support, and the same tokens SHALL NOT be attributed to more than one category.

#### Scenario: skill arm
- **WHEN** a run executes with a skill enabled
- **THEN** costs that are separately observable, such as the invocation request and response, are attributed to the skill with basis `observed`
- **AND** remaining agent work is not silently charged to the skill.

#### Scenario: skill instruction cost inside a model call
- **WHEN** skill instructions and other context are sent together in one model call and the provider reports one usage figure
- **THEN** the skill-instruction share is `unavailable` or `estimated` with the method named, and is not recorded as observed
- **AND** the call's tokens are counted once, in the call's own category.

### Requirement: comparison configurations
The harness SHALL support at least: native direct agent; native agent with relevant skills; current Agent-Workflow; minimal Agent-Workflow; single-mechanism ablations; and native-runtime replacements for custom mechanisms. The native baseline SHALL retain the native runtime's own capabilities, including its planning and tools, and SHALL NOT be weakened to make a treatment look better.

#### Scenario: native baseline is not weakened
- **WHEN** the native baseline executes
- **THEN** it has the same task, tools, permissions, context sources, and evaluation as the treatment
- **AND** only the declared orchestration difference distinguishes the arms.

### Requirement: JEV evaluation arm
JEV SHALL be evaluable as an independent arm, with fixed neutral evidence, recorded request identity and model, and its own token, latency, failure, and interpretation costs.

#### Scenario: JEV advises a decision
- **WHEN** a JEV arm runs a bounded decision
- **THEN** the answer distribution and request identity are recorded
- **AND** the outcome is scored by an evaluator that is not JEV.

### Requirement: SNAP integration and evaluation arm
SNAP SHALL be integrated into the existing benchmark project as an experimental arm using a minimal adapter, and SHALL be evaluated with the same independence requirements as JEV.

#### Scenario: equivalent question
- **WHEN** JEV and SNAP answer an equivalent question on the same neutral state
- **THEN** the comparison records the same state and question where the contracts allow
- **AND** mechanism-specific fields are preserved rather than forced into false equivalence.

### Requirement: semantic mechanism model identity
For each semantic mechanism call, the record SHALL contain the requested model identity and the resolved identity reported by the service. Experiment arms SHALL request a pinned model identifier where the service offers one. A moving alias SHALL be recorded as a moving alias.

#### Scenario: moving alias
- **WHEN** a service resolves a request for a moving alias to the same alias string
- **THEN** the record states that the resolved version is not pinned
- **AND** results from different dates under that alias are not treated as the same configuration.

### Requirement: reporting agreement between semantic mechanisms
A comparison between mechanisms SHALL report agreement and any independently verified cases individually. It SHALL NOT report comparative accuracy, calibration, or quality unless independent labels exist for the compared items. Usage reported by a mechanism SHALL be preserved as reported, and cost savings SHALL NOT be inferred from differences in reported usage.

#### Scenario: no independent labels
- **WHEN** two mechanisms are compared on items without independent labels
- **THEN** the report states top-choice agreement and lists specific cases checked against independent evidence
- **AND** it makes no accuracy ranking.

### Requirement: external service data handling
Before private repository content is transmitted to an external semantic service, the data-retention, data-use, and license terms of that service SHALL be verified and recorded, and secrets SHALL be excluded. Where terms are unverified, only non-private fixtures SHALL be transmitted.

#### Scenario: unverified terms
- **WHEN** a service's terms are unverified
- **THEN** a run that would send private context to it is rejected.

### Requirement: evaluator independence
A mechanism under evaluation SHALL NOT be the sole evaluator of its own output. Deterministic checks and artifact inspection SHALL take precedence; model-based judging SHALL be calibrated and blind where practical.

#### Scenario: self-evaluation rejected
- **WHEN** a JEV, SNAP, TypeSafe, or Agent-Workflow mechanism is under test
- **THEN** that mechanism cannot supply the only score of its own contribution.

### Requirement: evaluator identity recorded
Every score SHALL record whether it came from a deterministic check, a rubric, a model judge, or human review, together with the judge configuration.

#### Scenario: score provenance
- **WHEN** a result includes a model-generated score
- **THEN** the evaluator identity, model, prompt, and calibration evidence are recorded with it.

### Requirement: instrumentation overhead
The harness SHALL measure and report the cost of its own instrumentation, including tokens, time, and storage added by observation and evidence capture.

#### Scenario: overhead report
- **WHEN** a baseline is reported
- **THEN** instrumentation overhead is reported separately from task cost.

### Requirement: evidence retention and historical immutability
Raw evidence SHALL be retained with a machine-readable index. Historical benchmark results SHALL NOT be rewritten; new measurements SHALL be recorded as a new study.

#### Scenario: new study
- **WHEN** a new baseline is executed
- **THEN** it is stored under a new study identity
- **AND** BM3–BM6 artifacts remain byte-identical.

### Requirement: harness independence
The benchmark harness SHALL depend on a stable experimental contract rather than private Agent-Workflow modules, so it can drive other harnesses and survive a core rewrite.

#### Scenario: replacing the runtime
- **WHEN** Agent-Workflow's internal orchestration is replaced
- **THEN** existing experiment definitions remain executable through the stable contract
- **AND** only the adapter for the replaced runtime changes.

### Requirement: public evidence boundary
Evidence and documentation published in a public repository SHALL NOT contain absolute local filesystem paths, hostnames, network addresses, account names, or credential locations. Local roots SHALL be written as a placeholder (`<workspace>/`). Detailed operational evidence SHALL be retained outside the public repository; relocating a file within a public repository SHALL NOT be treated as making it private.

#### Scenario: publishing a study
- **WHEN** a study or document is prepared for a public repository
- **THEN** an automated or reviewed check finds no absolute local paths or private operational inventory in it.

### Requirement: mechanism register
The program SHALL maintain a register with one row per mechanism under evaluation, recording: the mechanism, the guarantee it provides, its cost, the native alternative, the experiment that tests it, and its disposition. A disposition SHALL be one of retain, simplify, replace, make optional, remove, or investigate, and SHALL cite the experiment evidence; a mechanism without such evidence SHALL be `investigate`.

#### Scenario: mechanism without evidence
- **WHEN** no experiment has produced evidence for a mechanism
- **THEN** its disposition is `investigate`
- **AND** no retain or remove decision is recorded for it.

### Requirement: foundation acceptance
The measurement foundation SHALL be accepted only when a pilot can attribute tokens and time to stages, compare two configurations on the same fixture, reproduce its own report from stored evidence, and demonstrate that the evaluator is independent of the mechanism under test.

#### Scenario: pilot acceptance
- **WHEN** the pilot completes
- **THEN** a reviewer can recompute every reported number from stored evidence
- **AND** the direct-agent baseline and at least one orchestrated configuration appear in the same comparison.
