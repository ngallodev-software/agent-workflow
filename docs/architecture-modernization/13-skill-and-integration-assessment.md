# 13 — Skill and Integration Assessment (Preliminary)

**Investigation date:** 2026-12-12
**Status:** Technical assessment plus minimal live verification (one call per
mechanism) and one batch triage comparison. This document makes no
effectiveness claim; every mechanism is still **insufficient evidence** until
measured in a controlled experiment.

## JEV decision support

### Identity and source

- Skill: `/lump/apps/jev-decision-support/skills/jev-decision-support/SKILL.md`
- Helper: `scripts/jev_decision.py` (367 lines)
- Repository: `jev-decision-support` at `2028745` (`main`), MIT license
- Dependency: TypeSafe SDK in an isolated `.venv`; `TYPESAFE_API_KEY`
- Installed in `~/.agents/skills`? **Yes** as of 2026-12-12 (symlink to the checkout).

### Execution model

**Model-based semantic provider with deterministic request construction and
validation.** The helper is not a deterministic decision engine:

- It validates state/question shapes, JSON, criteria, non-empty state, and
  local size ceilings (64 KiB request, 48 KiB questions).
- It computes canonical hashes and rejects unchanged revision requests unless a
  `change_reason` is supplied.
- `executeJevRequest` sends the built request through the TypeSafe SDK
  (`jev_system_one`); answers come from a remote model.
- It supports Choice, Noul, and Score, with 2–255 Choice options, 2–10 Score
  levels, and true/false Noul criteria.
- It returns a bounded answer distribution that an agent must interpret.

### Value proposition

Claimed: better bounded semantic decisions (choice, evidence sufficiency,
risk). Evidence available in this checkpoint:

- `DEC-010` records an Agentic-Jev manager pilot in which six frozen real
  manager tasks made **zero Jev calls**, and a later exploratory comparison
  against SWE-Lancer proposal labels matched public gold in **3 of 6** cases.
  That is a mechanism/replay observation, not an effectiveness cohort.
- No controlled comparison of JEV-assisted versus unassisted task outcomes was
  found.

### Net cost components

Skill instruction tokens; evidence preparation and neutralization; the remote
call; answer interpretation; validation; retries; and the risk of anchoring on
uncertain advice. These have not been measured against a counterfactual.

### Live verification (2026-12-12)

One minimal call each, after offline validation:

| Mechanism | Model reported | Question | Answer | Usage reported |
|---|---|---|---|---|
| JEV | `jev-1.14.0` | Does observed behavior satisfy the requirement? | noul 0.02 | 332 input, 21 output tokens |
| SNAP | `subq-snap-latest` | Does the ticket need billing handoff? | noul 0.9996 | 319 input, 0 output tokens |

Both credentials work. This is a single observational call per mechanism; it
does not measure decision quality or value. Two accounting notes for the
measurement contract: SNAP reported `output_tokens: 0` for a decision answer,
and SNAP returns the moving alias (`subq-snap-latest`) rather than a resolved
model version. Both must be recorded as reported, not normalized away.

### Preliminary disposition

**Unproven; optional skill only.** Do not make it a foundational dependency.
It is a reasonable experimental arm once the measurement foundation exists.
Its local validation/hash machinery is genuine engineering value, but it does
not make the decision itself deterministic.

## Head-to-head pilot: triage of 33 unique branches (2026-12-12)

The same neutral state (33 branch evidence records) and the same 33 Choice
questions (four dispositions) were sent to JEV and SNAP in one call each.

| Observation | JEV | SNAP |
|---|---|---|
| Top-choice agreement with the other | 16/33 | 16/33 |
| Mean P(abandoned) over 26 branches later classified superseded | 0.32 | 0.24 |
| The one regression candidate (`impl/msg-005-ack-action-repair-r4`) | abandoned (0.35) | valuable (0.43) |
| `fix/open-github-issues` (deterministically superseded) | insufficient (0.42) | regression (0.54) |
| Usage for the batch | 12,295 input / 2,459 output | 9,365 input / 0 output |

Observations:

- Both were conservative: neither assigned high probability to abandonment on a
  set that deterministic evidence mostly classifies as superseded.
- SNAP was more confident overall but not more accurate on the checkable cases.
- JEV was more conservative but also missed the regression candidate.
- Neither should be the sole judge of branch disposition, skill value, or any
  other semantic decision. They are useful as independent advisory signals.

This is one task with no ground-truth labels. It supports no general ranking of
JEV versus SNAP.

## SubQ SNAP

### Identity and source

- Skill: `/lump/apps/subq.ai/skills/subq-snap/SKILL.md`
- Client: `scripts/subq_snap.py` (470 lines, standard library only)
- Service: `https://api.subq.ai/v1` (SubQ Decisions API / System One)
- Authentication: `SUBQ_API_KEY`
- Models: `subq-snap-latest` (moving alias) or a pinned ID such as
  `subq-snap-1.3`
- Installed in `~/.agents/skills`? **Yes** (symlink to `subq.ai`).

### Execution model

**Model-based semantic provider with a thin HTTP client.** Noul, Choice, and
Score questions; 1–256 named questions; Choice supports 2–2,500 options on
current models; images (PNG/JPEG/WebP, 16 max, 4 MiB each, 23 MiB total); a
`--calibrate` mode that derives a Noul threshold from labeled cases; dry-run
validation. Retries are limited to 429/5xx with backoff.

### Unique capabilities versus JEV

- Native image input.
- Calibration workflow for Noul thresholds.
- Larger Choice cardinality.
- No SDK dependency (stdlib HTTP).
- Answers-only / pretty output modes for shell integration.

### Preliminary disposition

**Experimental candidate; not a runtime dependency.** There is no
Agent-Workflow integration for SNAP today. It should be integrated as a
benchmark/experimental arm first (see below), not added to the core.

## Functional equivalence matrix

| Responsibility | JEV | SNAP |
|---|---|---|
| Noul / Choice / Score primitives | Yes | Yes |
| Deterministic request validation | Yes (strict local ceilings, canonical hashes) | Yes (shape/size validation) |
| Revision/duplicate-request control | Yes (`previous_decision_sha256`, `change_reason`) | No built-in revision hash |
| Image evidence | No | Yes |
| Threshold calibration | No | Yes (`--calibrate`) |
| Transport | TypeSafe SDK | stdlib HTTPS |
| Local size ceilings | 64 KiB / 48 KiB | No local ceiling (request/server limits) |
| Choice cardinality | 2–255 | 2–2,500 current models |
| Independent evaluation of its own value | None | None |
| Requires external service | Yes | Yes |

They are functionally overlapping but not interchangeable: JEV contributes
revision discipline and a different service; SNAP contributes images,
calibration, and a dependency-free client.

## TypeSafe AI in Agent-Workflow

### What exists

- `semantic/typesafe.py`: optional provider implementing three routing
  questions (`routing.task_class` Choice, `routing.interaction_required` Noul,
  `routing.semantic_risk` Score), question set `routing/v2`, projector
  `routing-state/v2`.
- `decision_checkpoint.py`: a provider-neutral checkpoint for consequential
  decisions, with a policy and reconciliation gate (`DEC-010`, status
  "proposed / prototype approved").
- `decisions.py`: the decision registry and policy/fallback authority.
- Modes: `deterministic`, `typesafe`, `comparative`.

### What it is not

- It is not lifecycle, review, or acceptance authority.
- A successful schema-valid answer is not a correct answer.
- The provider is optional; the core runs without it.

### Evidence

- The routing-semantic study is reported complete with 120 cases for the three
  live routing seams (results repository). That measures routing behavior, not
  end-to-end workflow benefit.
- `agent-workflow-typesafe-ai` is a retired separate plugin; the capability is
  now an optional extra (`docs/TYPESAFE_PLUGIN_RETIREMENT.md`).
- The benchmark TypeSafe qualification calls are outside the paired arms and
  therefore measure nothing about treatment effects.

### Preliminary disposition

**Keep as an optional provider behind policy; evaluate the three routing
decisions separately from overall workflow value.** Do not cite routing
correctness as evidence that Agent-Workflow improves engineering outcomes.

## Required integration work for the experiment

1. Add a SNAP arm to the existing benchmark project using an experimental
   configuration; reuse the Agentic-JEV study scaffolding only after reviewing
   it.
2. Provide identical neutral state to JEV and SNAP where the question is
   equivalent; preserve mechanism-specific fields where it is not.
3. Fix evidence and question order; repeat only where nondeterminism matters.
4. Use independent deterministic checks and artifact inspection for scoring;
   never let JEV or SNAP judge their own contribution.
5. Record tokens, latency, tool/model calls, failures, and interpretation cost.
6. Obtain API keys/budget approval before any live call (Gate C).

## Security and licensing notes

- Both mechanisms transmit context to external services. Secret exclusion and
  data-retention review are mandatory before sending private repository data.
- JEV is MIT. SNAP's license and service terms were not verified in this
  checkpoint (open question).
- Neither skill should receive credentials or unrestricted provider payloads.

## Open questions

- Does the local JEV `.venv` have the SDK and credentials needed for a pilot?
- Is a SubQ API key available, and which model IDs does it permit?
- Can both mechanisms be compared on the same fixtures without sending
  confidential data?
- Does either mechanism reduce *total workflow* cost, or only move cost between
  stages?
