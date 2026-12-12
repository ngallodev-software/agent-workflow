# 03 — Authority and Conflicts

**Investigation date:** 2026-12-12
**Baseline:** `agent-workflow` `068ca99`, version 0.13.0.

## Authority model used in this investigation

| Layer | Authority | How it was treated |
|---|---|---|
| Executable behavior | Source at a pinned commit + sealed runtime artifacts | Evidence of actual behavior, not automatically intended behavior |
| Version identity | `VERSION` / `pyproject.toml` / release policy | Authoritative for the development version |
| Intent | OpenSpec changes (upstream) | Statements of intent whose implementation status was verified |
| Unfinished work | `docs/BACKLOG.md` | Declared sole unfinished-work register |
| Architecture description | `docs/ARCHITECTURE.md`, `README.md` | Claims checked against source |
| Historical record | `agent-workflow-lab-notebook`, Git history, benchmark results | Preserved as chronology, not active instruction |
| Skill behavior | Each skill's `SKILL.md` + scripts | Read directly |

## Conflicts and stale authorities

| # | Conflict | Evidence | Status |
|---|---|---|---|
| 1 | Benchmark README says Agent-Workflow `>=0.12,<0.13`; benchmark `pyproject.toml` requires `>=0.13,<0.14` | `agent-workflow-benchmark/README.md` badge vs `pyproject.toml` at `c9a3f55` | **Fixed locally** in the benchmark working tree (badge corrected); not committed |
| 2 | Jenkins benchmark compatibility stage pins `a4b0b3e0…` described as validated against Agent-Workflow 0.11.x, while the benchmark source is 0.6.9 requiring `>=0.13,<0.14` | `Jenkinsfile:68` comment vs benchmark `pyproject.toml` | **Unresolved CI/source drift** |
| 3 | `docs/internal/SKILL_FIRST_SIMPLIFICATION_PLAN.md` is marked "Accepted implementation direction for the 0.9 line"; repository is 0.13.0 | File header vs `VERSION` | **Stale active plan** |
| 4 | `docs/internal/ARCHITECTURE_SIMPLIFICATION_PLAN.md`, `PHASE6_CAPABILITY_ISOLATION.md`, `EVIDENCE_BOUNDARY_PHASE1.md` have no current status marker | File headers | **Unclassified historical plans** |
| 5 | `docs/BM3_TYPESAFE_JEV_OPTIMIZATION_AUDIT.md` and `docs/SEMANTIC_DECISION_AUDIT.md` are point-in-time audits in the active docs tree | File headers ("Before Benchmark Round 3", "0.11.6") | **Historical documents presented as current** |
| 6 | `specgen-aw` README carries `document-version: 0.2.12` and was last updated for Agent-Workflow 0.12 compatibility, while the SpecGen contract path was retired in 0.13.0 | `specgen-aw/README.md`; `docs/OPENSPEC_INTEGRATION.md`; CHANGELOG 0.13.0 | **Historical repository; not authoritative** |
| 7 | `agent-workflow-typesafe-ai` is documented as a retired plugin but its checkout has 9 uncommitted changes | `docs/TYPESAFE_PLUGIN_RETIREMENT.md`; `git status` at `467bf2e` | **Unclear local state; not authoritative** |
| 8 | `jev-decision-support` contains zero-byte files named after Python modules (`argparse`, `json`, `os` present but ignored; `shutil`, `subprocess` untracked) | `ls` and `git status` at `2028745` | **Local artifacts, not source; ignore or clean with owner approval** |
| 9 | Documentation links are unreliable | Codebase Memory doc-link scan: 158 mentions, 23 missing, 32 below threshold, 33 ambiguous | **Unresolved link rot** |
| 10 | `BACKLOG.md` declares itself the only unfinished-work register, but `SKILL_FIRST_SIMPLIFICATION_PLAN.md` describes an accepted architecture/sequence | `docs/BACKLOG.md` header vs internal plan | **Competing planning authority** |

## Update after approved actions (2026-12-12)

Conflicts 3, 4, and 10 were addressed by moving `docs/internal/` and
`BENCHMARK_PLUGIN_MIGRATION.md` to `docs/history/`, adding historical banners to
the two audits, and updating `README.md`, `docs/BACKLOG.md`, and the
release-drift-auditor skill to stop citing the 0.9 plan as active authority.
Conflict 1 (benchmark README drift) was corrected locally in the benchmark
working tree; conflict 2 (the Jenkins benchmark pin) remains open and needs a
tested CI change.
Conflicts 7 and 8 are local-state issues in sibling repositories, untouched.

## Verified non-conflicts

- **VERSION 0.13.0 vs the newest tag `v0.12.0`:** the CHANGELOG states
  "This is a development version; no `v0.13.0` release/tag has been published."
  This is a documented state, not an inconsistency.
- **`agent-workflow.yaml` `state_model: xdg-json-files` vs the SQLite index:**
  SQLite is explicitly a rebuildable projection under the state root
  (`DEC-007`), not the durable authority. The two statements are compatible.
- **README "OpenSpec is the preferred upstream planning/specification source"
  vs the presence of `specgen-aw`:** the SpecGen shared-contract path is
  retired; OpenSpec import is implemented in-tree with `native-job/v2`.

## Open questions

- Which document is the current architecture roadmap after 0.13.0? `BACKLOG.md`
  is the work register, but no current long-range architecture plan exists.
- Should historical audits stay in `docs/` with an explicit historical banner,
  or move to a `docs/history/` location?
- Is `agent-workflow-typesafe-ai` still maintained at all, and should its dirty
  state be preserved or discarded by its owner?
- Are the module-named directories in `jev-decision-support` accidental output
  from a broken install/test, or intentional fixtures?
