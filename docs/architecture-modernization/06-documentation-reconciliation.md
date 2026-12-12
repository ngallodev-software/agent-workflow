# 06 — Documentation Reconciliation

**Investigation date:** 2026-12-12
**Scope:** root Markdown, `docs/` (including `docs/internal/`,
`docs/DECISIONS/`, `docs/references/`, `docs/man/`), plus in-tree skills and
prompt packs where they act as planning material.

## Method

Each document was classified from its own header, its references, and its
relation to the 0.13.0 source. No document was removed or edited. "Historical"
does not mean worthless: audits, incidents, and decision records are evidence
and should be preserved, but they must not read as current instructions.

## Classification

| Document | Classification | Proposed action |
|---|---|---|
| `README.md` | Current and authoritative (product summary) | Keep; verify claims against benchmark results |
| `AGENTS.md` | Current (repository guidance index) | Keep |
| `CHANGELOG.md` | Current historical record | Keep |
| `SECURITY.md` | Current and authoritative policy | Keep |
| `DECISION_MODES.md` | Current (semantic mode semantics) | Keep; verify against `decisions.py` |
| `TYPESAFE_ARCHITECTURE_ALIGNMENT.md` | Current boundary statement | Keep; verify against code |
| `BENCHMARK_PLUGIN_MIGRATION.md` | Historical migration note | Add historical banner or move to history |
| `docs/ARCHITECTURE.md` | Current and authoritative | Keep |
| `docs/BACKLOG.md` | Current and authoritative work register | Keep; reconcile reference to the 0.9 plan |
| `docs/BENCHMARKS.md` | Current operating guide | Keep |
| `docs/CONTRIBUTING.md` | Current | Keep |
| `docs/OPERATIONS.md` | Current | Keep |
| `docs/INSTALLATION.md` | Current | Keep |
| `docs/OPENSPEC_INTEGRATION.md` | Current integration authority | Keep |
| `docs/MCP_SERVER.md` | Current | Keep |
| `docs/PLUGIN_API.md` | Current | Keep |
| `docs/PROMPT_PACKS.md` | Current | Keep |
| `docs/PUBLIC_JSON_API.md` | Current | Keep |
| `docs/RELEASE_EVIDENCE.md` | Current | Keep |
| `docs/TESTING.md` | Current | Keep |
| `docs/EXTERNAL_WORKER_BINDING.md` | Current contract | Keep |
| `docs/SEMANTIC_DECISION_COVERAGE.md` | Current boundary table | Keep |
| `docs/TYPESAFE_INPUT_AND_RESULT_SEMANTICS.md` | Current semantics | Keep |
| `docs/TYPESAFE_COMPARATIVE_EVALUATION.md` | Current opt-in feature | Keep; becomes historical if the feature is removed |
| `docs/TYPESAFE_PLUGIN_RETIREMENT.md` | Current migration note (short-lived) | Keep until migration is complete, then archive |
| `docs/references/WORKTREE_PREFLIGHT.md` | Current operator procedure | Keep |
| `docs/DECISIONS/DEC-002` | Accepted decision record | Keep |
| `docs/DECISIONS/DEC-007` | Accepted decision record (SQLite projection) | Keep |
| `docs/DECISIONS/DEC-008` | Historical initial benchmark decision | Keep as decision history |
| `docs/DECISIONS/DEC-009` | Accepted decision record (watcher-driven progression) | Keep; verify current relevance |
| `docs/DECISIONS/DEC-010` | Proposed / prototype approved | Keep; status must not be read as implemented |
| `docs/LEGACY_NOTES.md` | Historically valuable (already labeled) | Keep |
| `docs/BM3_TYPESAFE_JEV_OPTIMIZATION_AUDIT.md` | Historically valuable audit | Add explicit historical banner |
| `docs/SEMANTIC_DECISION_AUDIT.md` | Historically valuable audit (0.11.6) | Add explicit historical banner |
| `docs/internal/README.md` | Current note ("working notes kept for history") | Keep |
| `docs/internal/SKILL_FIRST_SIMPLIFICATION_PLAN.md` | **Superseded** (0.9 line) but referenced by `BACKLOG.md` as accepted architecture | Move to history; update the BACKLOG reference |
| `docs/internal/ARCHITECTURE_SIMPLIFICATION_PLAN.md` | Historically valuable plan | Move to history |
| `docs/internal/PHASE6_CAPABILITY_ISOLATION.md` | Historical phase notes | Move to history |
| `docs/internal/EVIDENCE_BOUNDARY_PHASE1.md` | Historical implementation proposal | Move to history |
| `docs/internal/repo-analysis/` (6 incident/research notes) | Historically valuable evidence | Move to history |
| `docs/man/*.1` (3 pages) | Unverified generated pages | Verify against current CLI or regenerate; do not delete unverified |
| `docs/architecture-modernization/` | Current investigation package | Keep |

## In-tree planning assets

| Asset | Classification | Note |
|---|---|---|
| `skills/` (7 skills) | Current product surface | Each skill is both documentation and behavior; evaluate separately |
| `prompt-packs/` (12 entries) | Mixed | Some are active packs; two `.tar.zst` archives and several packs are historical. `prompt-packs/README.md` is the index authority |
| `evals/` | Current development evaluation assets | Keep |
| `benchmarks/README.md` | Current pointer to packaged benchmark assets | Keep |

## Link rot evidence

The refreshed Codebase Memory index reports 158 documentation mentions with:

- 23 missing targets;
- 32 below the relevance threshold;
- 33 ambiguous targets.

This is objective evidence that documentation references have drifted. Link
repair should happen together with the archival moves, not before.

## Deletion and archival manifest

**Execution note (2026-12-12):** the manifest below was approved and executed
for moves and banners. `docs/internal/` and `BENCHMARK_PLUGIN_MIGRATION.md`
were moved to `docs/history/`; historical banners were added to the BM3 audit
and the 0.11.6 semantic audit; README, BACKLOG, and the release-drift-auditor
skill were updated to stop citing the 0.9 plan as active authority. Nothing was
deleted.

**Proposed moves (no deletion):**

1. `docs/internal/SKILL_FIRST_SIMPLIFICATION_PLAN.md` ->
   `docs/history/` with a superseded banner; update `docs/BACKLOG.md` to stop
   presenting it as the current accepted architecture.
2. `docs/internal/ARCHITECTURE_SIMPLIFICATION_PLAN.md`,
   `PHASE6_CAPABILITY_ISOLATION.md`, `EVIDENCE_BOUNDARY_PHASE1.md`, and
   `repo-analysis/` -> `docs/history/`.
3. `BENCHMARK_PLUGIN_MIGRATION.md` -> `docs/history/` or a historical banner.
4. Add `> Historical record. Not current guidance.` banners to
   `BM3_TYPESAFE_JEV_OPTIMIZATION_AUDIT.md` and `SEMANTIC_DECISION_AUDIT.md`.

**Proposed keeps:**

- All `docs/DECISIONS/` records, including proposed DEC-010.
- `LEGACY_NOTES.md` (already historical).
- All current operational, contract, security, and integration documents.

**Nothing is proposed for deletion at this stage.** Unique audits, incident
notes, and decision history are evidence and should not be discarded merely
because their implementation is obsolete.

## Open questions

- Is `DEC-009` (watcher-driven orchestrator progression) still the active model,
  or has supervision replaced the watcher?
- Are the three man pages generated from the current CLI, and by what command?
- Should `docs/history/` live in this repository or in the lab notebook? The
  notebook is the long-term chronology authority; this repository should keep
  only what a contributor needs to understand current decisions.
