# Proposal: measurement foundation

## Why

Agent-Workflow has a large architecture and only single-pair development benchmark observations. There is no reproducible way to attribute cost to a mechanism, no native-agent baseline with contemporary capabilities, and no independent evaluation of JEV, SNAP, or TypeSafe. Without that, every simplification or retention decision is opinion rather than evidence.

## What Changes

- Define one stable experimental contract for tasks, environments, configurations, observable events, accounting, evaluation, and evidence artifacts.
- Require token/cost accounting that distinguishes measured values from unavailable ones.
- Require attribution of cost to stages, agents, skills, and integrations.
- Include a genuine native-agent baseline and skill-assisted native arms.
- Add JEV and SNAP as independent experimental arms in the existing benchmark project.
- Require evaluator independence: a mechanism must not be the sole judge of its own value.
- Measure instrumentation overhead.
- Preserve historical results unchanged and retain raw evidence.
- Keep the harness usable if Agent-Workflow is rewritten by depending on a stable contract rather than private core modules.

This change does **not** modify Agent-Workflow runtime behavior. It creates the measurement authority and the implementation plan for the benchmark project.

## Capabilities

### New Capabilities

- `measurement-foundation`: experiment identity, event observation, accounting, attribution, comparison configurations, JEV/SNAP evaluation, evaluator independence, overhead, retention, harness independence, and acceptance criteria.

### Modified Capabilities

(none; the project has no existing OpenSpec specs)

## Impact

- `agent-workflow-benchmark`: experimental contract, adapters, scoring, reporting.
- `agent-workflow-benchmark-results`: new evidence under a new study directory; historical studies untouched.
- `agent-workflow`: no runtime change; optional consumers of JEV/SNAP/TypeSafe only.
- Skills: `jev-decision-support`, `subq-snap` (experimental invocation, not runtime dependency).
- Documentation: `docs/architecture-modernization/09`–`12`, benchmark docs.
