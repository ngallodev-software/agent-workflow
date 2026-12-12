# Measurement foundation requirements

## ADDED Requirements

### Requirement: stable experiment identity
Every experiment SHALL record a stable identity sufficient to reproduce it: task fixture digest, environment, execution configuration, permitted capabilities, expected outputs, cost-accounting method, evaluator identity, source revisions, model and provider identities, tool versions, and configuration.

#### Scenario: reproducing a reported comparison
- **WHEN** an experiment result is published
- **THEN** the recorded identity resolves every input needed to re-execute the same task and configuration
- **AND** a changed input produces a different experiment identity.

### Requirement: observable event stream
The harness SHALL capture execution events with stable identifiers for run, task, agent, model call, tool call, state transition, retry, checkpoint, artifact, and evaluation result, preserving parent-child relationships.

#### Scenario: attributing a retry
- **WHEN** a task retries after a failure
- **THEN** each attempt and its cost appear as a child of the same task
- **AND** retry cost is distinguishable from first-attempt cost.

### Requirement: token accounting without zero imputation
Token accounting SHALL record input, output, cached input, and reasoning tokens where the provider exposes them, and SHALL report an unavailable category as `unavailable`, never as zero.

#### Scenario: provider omits reasoning tokens
- **WHEN** a provider response contains no reasoning-token field
- **THEN** the recorded reasoning-token value is `unavailable`
- **AND** total billed tokens are still reported from the fields that exist.

### Requirement: cost accounting with pricing provenance
Cost accounting SHALL distinguish provider-billed cost from locally estimated cost and SHALL record the model, provider, and pricing snapshot used for any estimate.

#### Scenario: estimated cost
- **WHEN** a run's cost is computed locally
- **THEN** the record names the pricing source and date
- **AND** it is labeled estimated, not billed.

### Requirement: mechanism attribution
The harness SHALL support attributing tokens, time, and calls to specific stages, agents, skills, and integrations, including repeated context acquisition, validation, routing, coordination, recovery, and failed work.

#### Scenario: skill arm
- **WHEN** a run executes with a skill enabled
- **THEN** the skill's instruction, invocation, and output-interpretation costs are separately attributable
- **AND** remaining agent work is not silently charged to the skill.

### Requirement: comparison configurations
The harness SHALL support at least: native direct agent; native agent with relevant skills; current Agent-Workflow; minimal Agent-Workflow; single-mechanism ablations; and native-runtime replacements for custom mechanisms.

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

### Requirement: foundation acceptance
The measurement foundation SHALL be accepted only when a pilot can attribute tokens and time to stages, compare two configurations on the same fixture, reproduce its own report from stored evidence, and demonstrate that the evaluator is independent of the mechanism under test.

#### Scenario: pilot acceptance
- **WHEN** the pilot completes
- **THEN** a reviewer can recompute every reported number from stored evidence
- **AND** the direct-agent baseline and at least one orchestrated configuration appear in the same comparison.
