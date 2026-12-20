# Mechanism Register

Normative requirement: the "mechanism register" requirement in
`openspec/changes/measurement-foundation/specs/measurement-foundation/spec.md`.
This file is the register. It is a stub: columns are fixed, rows are the
mechanisms currently known, and a cell says **not measured** or **to be
identified** where no evidence exists. No row records a measured cost or
benefit.

Rules:

- A mechanism with no cited experiment result has disposition `investigate`.
- The disposition vocabulary is from `11-experimental-design.md` (retain,
  simplify, replace, make optional, remove, investigate).
- The "Provisional view" column is the initial hypothesis from the README
  (section 6). It is a hypothesis, not a disposition.
- Experiment IDs refer to the register in `11-experimental-design.md`. Pilot
  results in 16 are descriptive and are not cited as evidence for a
  disposition.

| Mechanism | Guarantee it provides | Cost | Native alternative | Experiment | Provisional view | Disposition |
|---|---|---|---|---|---|---|
| Durable lifecycle and sealed evidence | Run state and evidence survive interruption and cannot be silently rewritten | Not measured | To be identified (native session resume, if any, is untested) | EXP-003 | Essential | investigate |
| Worktree and source provenance | Work is tied to a known source revision and isolated checkout | Not measured | Native git worktree use by the agent, unconfirmed | EXP-001 (overhead only) | Essential | investigate |
| OpenSpec import | Planning traceability into a native job | Not measured | Native agent reading the spec directly | Not assigned | Likely beneficial, narrow | investigate |
| SQLite projection | Rebuildable read-only view of state | Not measured | None identified | Not assigned | Likely beneficial | investigate |
| Persistent messaging and steering | Operator and agent messages survive restarts | Not measured | Native interactive session | Not assigned | Potentially beneficial | investigate |
| Multi-agent and orchestrator hierarchy | Parallel decomposition with coordination | Coordination cost not measured | Native single agent; native sub-agents, unconfirmed | EXP-007 | Unproven | investigate |
| TypeSafe routing shadow | Semantic routing advice behind policy | Not measured end to end | Deterministic routing | EXP-006 | Unproven | investigate |
| JEV skill | Bounded semantic decision advice with request validation | Per-call usage observed once (see 13); not a cost estimate | Unassisted native decision | EXP-004; EXP-009 (advisory only) | Unproven | investigate |
| SNAP skill | Same, plus images and threshold calibration | Per-call usage observed once (see 13); not a cost estimate | Unassisted native decision; JEV | EXP-004, EXP-005; EXP-009 (advisory only) | Unproven | investigate |
| Prompt packs (12) | Reusable instruction bundles | Instruction tokens not measured | Inline prompt equivalent | EXP-008 | Unproven | investigate |
| MCP server | Read-only convenience surface | Not measured | Direct CLI | Not assigned | Optional | investigate |
| Benchmark plugin | Development-time measurement | Not measured | The benchmark repository itself | Not assigned | Development-time | investigate |
| Instrumentation (this program's own) | Attribution of cost to stages | Overhead reported in pilot logs; not yet evaluated against the predeclared fraction | Minimal observation mode | EXP-001, H9 | Not applicable | investigate |

Owner and review date for each row are not yet assigned (open).
