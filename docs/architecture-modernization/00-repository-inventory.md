# 00 — Repository Inventory

**Investigation date:** 2026-12-12. **Scope:** local repositories under
`<workspace>` associated with Agent-Workflow, plus the installed skills under
the operator skill directory. This is a discovered topology, not an assumed list. It is the
pre-reconciliation snapshot (S0). Local checkout roots are written as `<workspace>/`, and the
per-worktree inventory is shown without home-directory locations; the detailed
list is retained privately.

## Method

- Enumerated `<workspace>` and matched names/remotes against Agent-Workflow
  manifests, install scripts, Jenkinsfile, docs, and skills.
- Read `pyproject.toml`, `agent-workflow.yaml`, install scripts, and READMEs for
  runtime edges.
- Used `codebase-memory-cli projects` to confirm indexed projects; one index
  (`agent-workflow`) was refreshed. Sibling repositories were inspected with
  Git and source tools, not indexed in this checkpoint.
- Worktrees were enumerated with `git worktree list` from the main repository.

## Repository table

| Repository | Path | Classification | HEAD | Branch | Version / identity | Worktree state |
|---|---|---|---|---|---|---|
| agent-workflow | `<workspace>/agent-workflow` | **Core runtime** | `068ca99` | `master` | 0.13.0 (`VERSION`, `pyproject.toml`) | clean |
| agent-workflow-benchmark | `<workspace>/agent-workflow-benchmark` | **Benchmark/evaluation infrastructure** | `c9a3f55` | `main` | 0.6.9 | clean |
| agent-workflow-benchmark-results | `<workspace>/agent-workflow-benchmark-results` | **Benchmark/evaluation infrastructure (evidence)** | `b6f7b42` | `main` | n/a | clean |
| agent-workflow-comparative-eval | `<workspace>/agent-workflow-comparative-eval` | **Optional integration** (statistics/contracts library) | `83fd1ca` | `master` | 0.3.4 pinned by benchmark | clean |
| specgen-aw | `<workspace>/specgen-aw` | **Specification/planning infrastructure (historical)** | `4344707` | `master` | doc-version 0.2.12 | clean |
| agent-workflow-spec-contracts | `<workspace>/agent-workflow-spec-contracts` | **Specification/planning infrastructure (historical)** | `ee32eca` | `master` | frozen `native-job/v1` contract | clean |
| agent-workflow-typesafe-ai | `<workspace>/agent-workflow-typesafe-ai` | **Optional integration (retired plugin)** | `467bf2e` | `master` | 0.1.3 adapter | **9 dirty files** |
| typesafe-ai-implementation-skill | `<workspace>/typesafe-ai-implementation-skill` | **Skill** (TypeSafe/Jev integration playbook) | `d4748e3` | `master` | n/a | clean |
| jev-decision-support | `<workspace>/jev-decision-support` | **Skill** (JEV) | `2028745` | `main` | n/a | **3 dirty entries** |
| subq.ai | `<workspace>/subq.ai` | **Skill source** (SubQ Savant/SNAP) | `191ebe9` | `main` | n/a | clean |
| private-lab-notebook | `<workspace>/private-lab-notebook` | **Historical record** (private) | `903aac2` | (a notes branch) | n/a | **2 dirty entries** |
| codebase-memory-cli | `<workspace>/codebase-memory-cli` | **Independent project, shared concepts** (operator tool) | `f2b5428a0` | `main` | `dev` | **7 dirty entries** |
| herdr | `<workspace>/herdr` | **Independent project, shared concepts** (terminal multiplexer / optional host) | `65e35a38` | default | n/a | dirty |
| agentic-workflow | `<workspace>/agentic-workflow` | **Historical/experimental** | `4be5958` | default | Jan 2026 snapshot | dirty |

Additional directories that are **not** separate repositories in the current
topology:

- `agent-workflow-worktrees/` and `.worktrees/` contain Git worktrees of
  `agent-workflow` (see below).
- `aw-evidence-001`, `aw-openspec-004`, `aw-openspec-execution-20261013`,
  `aw-openspec-integration-20261014`, `aw-openspec-multitask-20261014` are
  worktrees of `agent-workflow`.
- `benchmark-runs/` and `runs/` are output/data directories, not source
  authorities.
- `subq.ai` is the source checkout for the installed `subq-snap` and
  `subq-savant` skills.

## Worktrees of `agent-workflow` (23 entries)

Main checkout plus 22 linked worktrees:

| Location | Branch |
|---|---|
| `<workspace>/agent-workflow` | `master` |
| `<worktree-root>/aw-gitdir-001` | `impl/aw-gitdir-001` |
| `.../comp-001` | `impl/comp-001` |
| `.../contract-001-aw` | `impl/contract-001-aw` (merged) |
| `.../ext-steering-sol-review` | `review/ext-steering-sol` |
| `.../git-lease-001` | `impl/git-lease-001` (merged) |
| `.../h0-00` | `impl/h0-00` |
| `.../h0-01` | `impl/h0-01` |
| `.../jenkins-benchmark-pin-luna1` | `impl/jenkins-benchmark-pin-luna1` (merged) |
| `.../lease-001` | `impl/lease-001` |
| `.../rel-002-20261001` | `chore/rel-002-security-closeout` |
| `.../remove-claude-runtime-luna1` | `impl/remove-claude-runtime-luna1` (merged) |
| `.../task-004` | `impl/task-004` |
| `.../terminal-dup-diagnosis-luna1` | `impl/terminal-dup-diagnosis-luna1` (merged) |
| `.../terminal-dup-diagnosis-luna2` | `impl/terminal-dup-diagnosis-luna2` (merged) |
| `<workspace>/.worktrees/aw-cbm-cli-policy` | `chore/codebase-memory-cli-policy-20261129` (merged) |
| `<workspace>/agent-workflow-worktrees/fix-launch-prompt-and-workflow-eval` | `fix/launch-prompt-cli-and-workflow-evaluation` (merged) |
| `<workspace>/agent-workflow-worktrees/review-open-github-issues` | detached HEAD |
| `<workspace>/aw-evidence-001` | `fix/evidence-001-collector` (merged) |
| `<workspace>/aw-openspec-004` | `feat/openspec-dependent-tasks` (merged) |
| `<workspace>/aw-openspec-execution-20261013` | `test/openspec-phase0-execution` (merged) |
| `<workspace>/aw-openspec-integration-20261014` | `feat/openspec-host-integration` (merged) |
| `<workspace>/aw-openspec-multitask-20261014` | `test/openspec-multitask-qualification` (merged) |

All worktree states were read-only inspected. No worktree was modified or
removed.

## Installed skills relevant to this mandate

At the snapshot, the operator skill directory contained the Codebase Memory
skill and the SNAP skill (a link to the `subq.ai` checkout), among others that
are not relevant here and are not listed. The JEV skill lives in its own
checkout and was not linked into the operator skill directory at that time (it
was linked later; see 13). The full installed-skill inventory is retained
privately.

## Evidence notes

- Versions are from each repository's `VERSION`/`pyproject.toml`/README badge
  where present; `n/a` means no version authority was found or needed.
- Dirty counts are `git status --porcelain` line counts at the investigation
  date. They may include untracked artifacts; no attempt was made to clean them.
- `agentic-workflow` predates the current architecture line and is retained only
  as historical context. It is not an active dependency.
