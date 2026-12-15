# 13 — Skill and Integration Assessment (Preliminary)

**Investigation date:** 2026-12-12
**Status:** technical assessment (source reading, S0) plus later live
sections (S1): one minimal call per mechanism and one batch triage call per
mechanism, four calls in total. The source-reading sections describe the state
before any call; the "Live verification" and "Head-to-head" sections describe
the later calls. This document makes no effectiveness claim; every mechanism
is still **insufficient evidence** until measured in a controlled experiment.

**Data handling:** both mechanisms transmit the supplied state to an external
service. The batch triage sent branch names, commit identifiers, and
line-sample statistics derived from this repository, not source text
(**Unverified:** the exact payload was not retained in this repository). The
services' data-retention terms and SNAP's license terms were **not verified**.
No further private context may be transmitted until they are (see "Security
and licensing notes").

## JEV decision support

### Identity and source

- Skill: `jev-decision-support/skills/jev-decision-support/SKILL.md` in the JEV checkout
- Helper: `scripts/jev_decision.py` (367 lines)
- Repository: `jev-decision-support` at `2028745` (`main`), MIT license
- Dependency: TypeSafe SDK in an isolated `.venv`; `TYPESAFE_API_KEY`
- Installed in the operator skill directory? **Yes** as of 2026-12-12 (symlink to the checkout).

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
  against SWE-Lancer proposal labels that matched public gold in 3 of 6 cases.
  Both figures are quoted from `DEC-010`; they were not re-derived here
  (**Unverified**). The 3-of-6 result is a replay observation on six cases
  and not an effectiveness estimate.
- No controlled comparison of JEV-assisted versus unassisted task outcomes was
  found.

### Net cost components

Skill instruction tokens; evidence preparation and neutralization; the remote
call; answer interpretation; validation; retries; and the risk of anchoring on
uncertain advice. These have not been measured against a counterfactual.

### Live verification (2026-12-12)

One minimal call each, after offline validation:

| Mechanism | Model requested | Model reported in response | Question | Answer | Usage as reported |
|---|---|---|---|---|---|
| JEV | not recorded (**Unverified**) | `jev-1.14.0` | Does observed behavior satisfy the requirement? | noul 0.02 | 332 input, 21 output tokens |
| SNAP | not recorded (**Unverified**) | `subq-snap-latest` | Does the ticket need billing handoff? | noul 0.9996 | 319 input, 0 output tokens |

The calls returned answers, so the credentials were usable. This is a single
observational call per mechanism; it does not measure decision quality or
value. Notes for the measurement contract:

- SNAP reported `output_tokens: 0` for a decision answer. This is recorded as
  reported. It is not evidence that the call had no output cost, and it must
  not be converted to a saving or to "unavailable". Whether the provider
  counts decision output in another field is unknown.
- SNAP's response carries the moving alias, not a resolved version, so the
  model identity is not pinned. The skill documents pinned IDs (for example
  `subq-snap-1.3`); experiment arms should request a pinned ID where one is
  available and record both requested and resolved identities.
- The requested identity was not recorded for either call; the contract
  requires recording it, so these calls are not reproducible from the record.
- Neither usage figure states whether input tokens include cached tokens, so
  no derived total is computed here (see the accounting requirement).

### Preliminary disposition

**Unproven; optional skill only.** Do not make it a foundational dependency.
It is a reasonable experimental arm once the measurement foundation exists.
Its local validation/hash machinery is genuine engineering value, but it does
not make the decision itself deterministic.

## Head-to-head pilot: triage of 33 unique branches (2026-12-12)

The same neutral state (33 branch evidence records) and the same 33 Choice
questions (four dispositions) were sent to JEV and SNAP in one call each.
Branch evidence was drawn from deterministic Git counts and sampled-line
statistics. There are no independent ground-truth labels for these 33 branches.

| Observation | JEV | SNAP |
|---|---|---|
| Same top choice as the other service | 16/33 | 16/33 |
| Usage as reported by the service (not a total) | 12,295 input / 2,459 output | 9,365 input / 0 output |

Specific cases that were checked against deterministic Git evidence:

| Case | Deterministic evidence | JEV | SNAP |
|---|---|---|---|
| `fix/open-github-issues` | PR #91 is merged; 18 of 20 sampled added lines are in master | insufficient_evidence (0.42) | regression_fix (0.54) |
| `impl/msg-005-ack-action-repair-r4` | Only branch dispositioned `regression_candidate` (1 of 20 sampled added lines in master; 14 of 20 sampled removed lines still in master) | abandoned_superseded (0.35) | valuable_unmerged (0.43) |

What this does and does not show:

- Agreement is 16 of 33 between two services. Agreement is not accuracy.
- Two cases were checked against deterministic evidence. Two cases do not
  support a statement about which service is more accurate, better calibrated,
  more conservative, or more confident. Earlier drafts of this document made
  such comparisons; they relied on the provisional triage labels, which are not
  independent, and have been removed. Per-branch probabilities remain in
  `evidence/branch-triage.json`.
- Token usage is reported as the services returned it. The `0` output tokens
  for SNAP is a reported value with unknown meaning, so the two usage rows are
  not comparable and imply no cost difference. No cost saving is inferred.
- Requested versus resolved model identity for the batch was not recorded
  separately (**Unverified**); the single-call identities above apply.
- Neither service should be the sole judge of branch disposition. Output is
  advisory only, and branch deletion is not based on it (see 01).

This is one task with no independent labels. It supports no general ranking of
JEV versus SNAP.

## SubQ SNAP

### Identity and source

- Skill: `subq.ai/skills/subq-snap/SKILL.md` in the SubQ checkout
- Client: `scripts/subq_snap.py` (470 lines, standard library only)
- Service: `https://api.subq.ai/v1` (SubQ Decisions API / System One)
- Authentication: `SUBQ_API_KEY`
- Models: `subq-snap-latest` (moving alias) or a pinned ID such as
  `subq-snap-1.3`
- Installed in the operator skill directory? **Yes** (symlink to `subq.ai`).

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
6. Set a per-stage budget cap and verify service terms before further live
   calls (Gate C). The live calls already made are described above.

## Security and licensing notes

- Both mechanisms transmit context to external services. Secret exclusion and
  data-retention review are mandatory before sending private repository data.
- The data-handling, retention, and training-use terms of both services were
  **not verified**. Verify them before any further transmission of private
  context, including further runs of the branch-triage kind.
- The JEV checkout reports an MIT license (not re-checked here). SNAP's license
  and service terms were **not verified** (open question).
- Neither skill should receive credentials or unrestricted provider payloads.

## Open questions

- Resolved at S1: the JEV and SNAP calls succeeded, so the SDK and keys worked
  in that environment. Which pinned SNAP model IDs the key permits remains
  open.
- Which services' terms permit transmitting repository-derived private context?
- Can both mechanisms be compared on the same fixtures without sending
  confidential data?
- Does either mechanism reduce *total workflow* cost, or only move cost between
  stages?
