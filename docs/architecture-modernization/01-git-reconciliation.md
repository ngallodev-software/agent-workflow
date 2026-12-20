# 01 — Git Reconciliation

**Repository:** `<workspace>/agent-workflow`
**Investigation date:** 2026-12-12
**Default branch:** `master` (`origin/HEAD` -> `origin/master`)
**Baseline:** `master` = `origin/master` = `068ca99` (2026-12-07)
**Snapshots:** the sections up to "Proposed reconciliation plan" describe the
pre-reconciliation state (S0). "Execution record" and "Cleanup provenance"
describe the state after local cleanup (S1). Absolute paths are replaced by
`<workspace>/`; the detailed per-worktree inventory is kept privately.

## Method and safety

- `git fetch --all` was run for the main repository and the inspected sibling
  repositories. No prune, reset, checkout, merge, rebase, or push was performed.
- Branch divergence was computed against `master` with `git rev-list`,
  `git merge-base --is-ancestor`, and `git cherry` (patch equivalence).
- Pull request state was read with `gh pr list --state all`.
- `git cherry` is a heuristic: it compares patch IDs, so a rebased or
  conflict-resolved commit may appear unique even when its intent is merged, and
  vice versa. Final deletion requires a diff spot check or an archive tag.
- At S0 no branch was deleted and no stash was dropped. Later deletions are
  described in the execution record.

## Summary

| Fact | Value |
|---|---|
| Local branches (including `master`) | 93 |
| Local branches merged into `master` | 13 |
| Local branches with zero unique commits (patch-equivalent) | 46 |
| Local branches with unique commits | 33 |
| Remote-tracking heads | 14 (`origin/master` + 13) |
| Stale remote-tracking refs | 1 (`origin/fix/open-github-issues`, deleted upstream) |
| Worktree entries | 23 (main + 22 linked) |
| Stashes | 5 |

## Disposition policy

**KEEP / MERGE / REBASE / ARCHIVE / DELETE / INVESTIGATE.** For this repository:

- `DELETE` means the branch content is already in `master` (merged or
  patch-equivalent) and the branch is not checked out in a worktree.
- `ARCHIVE` means unique historical work that should be preserved under an
  immutable tag/name but not remain an active branch.
- `INVESTIGATE` means unique commits that need a diff review before any
  disposition.
- Branches checked out in a worktree are `KEEP` until the worktree is reviewed.

## Merged branches (13) — DELETE after worktree retirement

| Branch | Tip |
|---|---|
| chore/codebase-memory-cli-policy-20261129 | `59a2e7e` |
| feat/openspec-dependent-tasks | `f0dbe91` |
| feat/openspec-host-integration | `40f5516` |
| fix/evidence-001-collector | `31b4c57` |
| fix/launch-prompt-cli-and-workflow-evaluation | `0ea2722` |
| impl/contract-001-aw | `4d97549` |
| impl/git-lease-001 | `0964a43` |
| impl/jenkins-benchmark-pin-luna1 | `81fc3cf` |
| impl/remove-claude-runtime-luna1 | `988f4fe` |
| impl/terminal-dup-diagnosis-luna1 | `988f4fe` |
| impl/terminal-dup-diagnosis-luna2 | `988f4fe` |
| test/openspec-multitask-qualification | `36c1761` |
| test/openspec-phase0-execution | `a725c04` |

All 13 are still checked out in worktrees. A worktree must be confirmed clean
and removed before its branch is deleted.

## Patch-equivalent branches (46) — DELETE after sample verification

All have zero commits that `git cherry master` considers unapplied, but are not
ancestors of `master` (typically rebased or squash-merged work).

`agent/maint-004-r2` `109f689`, `agent/maint-005-r2` `c6aafd7`,
`agent/prompt-pack-lifecycle-fix-20260829` `e4cfd25`,
`codex/ext-host-002` `f5e7156`, `fix/jenkins-hook-trigger` `3cebfe5`,
`fix/launcher-ticket-env-20260907` `e997903`,
`fix/profile-budget-20260907` `c3eeb4f`,
`impl/bkl-001-luna-20260727` `f60c90c`,
`impl/comm-correctness-20260907` `89d6e8f`,
`implement/term-001-terminal-projection` `52ecbf6`,
`impl/h0-01-retry2` `b077d7c`, `impl/h2-00` `447b907`, `impl/h2-01` `01bf598`,
`impl/h3-02` `6c89033`, `impl/hard-001` `02fa188`, `impl/hier-001` `529a12c`,
`impl/hier-002` `20b8594`,
`impl/idx-002-nofollow-repair-r2-20260802` `8525628`,
`impl/idx-002-symlink-repair-r1` `b53c96d`, `impl/life-001` `733747b`,
`impl/maint-004` `51170b8`, `impl/maint-007a-r1` `f7f8621`,
`impl/maint-007b-r1` `765a1b2`, `impl/maint-007c-r1` `79f2b03`,
`impl/msg-002-r2` `aa4cdb2`, `impl/proc-004-completion-atomic` `d61a3e4`,
`impl/proc-004-pending-reuse-repair-r2-20260802` `dddd8f3`,
`impl/proc-005-lifecycle-closeout-20260731` `1e31cf7`,
`impl/public-contracts-20260907` `be38fbd`,
`impl/sup-002-gate-repair-r2-20260802` `7bc9ce4`, `impl/task-004` `90ee725`,
`impl/typesafe-eval-host` `6443a59`, `impl/watch-cleanup-20260907` `fd9a892`,
`integrate/incremental-01-through-07` `3c22b41`,
`integrate/incremental-08-through-11` `4011ccf`,
`integrate/incremental-12-through-13` `17ac241`,
`integrate/overlay-077-modular` `f25fc02`,
`integration/benchmark-docs-corrections-20260802` `9796e20`,
`integration/increment-14-17-20260802` `597735a`,
`integration/source-078-final-20260802` `5365885`,
`proc-006-fix-reuse-20260729` `0a5aeaa`, `release/0.7.5` `3705ca4`,
`repair/proc-002-r4` `11d0ab5`, `review/ext-steering-sol` `cbc0e08`,
`review/h3-01` `ce1c50c`, `review/public-contracts-20260907` `20d94b6`.

`review/ext-steering-sol` is checked out in a worktree and is therefore KEEP
until that worktree is reviewed. `impl/task-004` is also checked out.

## Unique-commit branches (33) — INVESTIGATE / ARCHIVE

Ahead counts and tips:

| Branch | Tip | Unique commits | Date | Preliminary disposition |
|---|---|---|---|---|
| chore/rel-002-security-closeout | `ed6a53a` | 1 | 2026-10-01 | KEEP (worktree) then INVESTIGATE |
| fix/evidence-001-patch-capture | `ff85ba7` | 2 | 2026-10-15 | INVESTIGATE |
| fix/open-github-issues | `f59ec15` | 1 | 2026-12-07 | INVESTIGATE (post-merge commit?) |
| fix/prompt-pack-continuation-recovery | `82fd8ad` | 1 | 2026-08-29 | ARCHIVE |
| impl/aw-gitdir-001 | `a6c9b22` | 1 | 2026-08-30 | KEEP (worktree) then INVESTIGATE |
| impl/benchmark-man-page-20260801 | `e630cab` | 1 | 2026-08-02 | ARCHIVE |
| impl/comp-001 | `d2e05ca` | 1 | 2026-08-30 | KEEP (worktree) then INVESTIGATE |
| impl/h0-00 | `9a0d5df` | 4 | 2026-09-17 | KEEP (worktree) then INVESTIGATE |
| impl/h0-00-retry3 | `df21bcc` | 1 | 2026-09-18 | ARCHIVE |
| impl/h0-00-retry4 | `baa6d24` | 1 | 2026-09-18 | ARCHIVE |
| impl/h0-01 | `daf4ca3` | 1 | 2026-09-17 | KEEP (worktree) then INVESTIGATE |
| impl/hard-002-rerun-20260726 | `a4c7400` | 1 | 2026-07-26 | ARCHIVE |
| impl/hard-005 | `1973eff` | 1 | 2026-07-26 | ARCHIVE |
| impl/hook-dogfood-001 | `b86fc0a` | 1 | 2026-07-26 | ARCHIVE |
| impl/lease-001 | `4b265e8` | 1 | 2026-08-30 | KEEP (worktree) then INVESTIGATE |
| impl/msg-001-acceptance-r4 | `8e8404d` | 2 | 2026-07-29 | ARCHIVE |
| impl/msg-001-acceptance-repair-r3 | `1a2f017` | 1 | 2026-07-29 | ARCHIVE |
| impl/msg-005-ack-action-repair-r4 | `ad6b85d` | 5 | 2026-08-01 | ARCHIVE |
| impl/msg-005-closeout-r2 | `1c20303` | 3 | 2026-08-01 | ARCHIVE |
| impl/msg-005-restart-reconstruction | `7001842` | 1 | 2026-07-31 | ARCHIVE |
| impl/msg-005-review-fix-r3 | `e2b411d` | 4 | 2026-08-01 | ARCHIVE |
| impl/msg-005-status-repair | `91f2fc3` | 2 | 2026-07-31 | ARCHIVE |
| impl/orch-cli-entrypoints-20260802 | `d7d7083` | 1 | 2026-08-02 | ARCHIVE |
| impl/proc-001-r1 | `6e56fe7` | 4 | 2026-07-28 | ARCHIVE |
| impl/proc-005 | `0647baf` | 1 | 2026-07-28 | ARCHIVE |
| impl/proc-005-interactive-r3 | `74ac98c` | 2 | 2026-07-28 | ARCHIVE |
| impl/proc-005-operator-enforcement-r2 | `e29d4ac` | 2 | 2026-08-01 | ARCHIVE |
| impl/rel-009-jenkins-post-commit-r2-20260802 | `0eec5c1` | 1 | 2026-08-02 | ARCHIVE |
| refactor/phase0-2-checkpoint4-20260824 | `7648418` | 4 | 2026-08-25 | INVESTIGATE (major refactor; 1013 files, −54,729 lines) |
| refactor/phases8-9 | `e708825` | 2 | 2026-08-29 | ARCHIVE |
| review/h3-00 | `1f4a16d` | 1 | 2026-09-18 | ARCHIVE |
| review/h3-00-retry2 | `ce6a435` | 1 | 2026-09-18 | ARCHIVE |
| terra/jenkins-011-test-migration | `7485ed6` | 1 | 2026-09-20 | INVESTIGATE |

Most unique branches are July–September dogfooding artifacts behind 600–1000
commits. Their diffs are small documentation/evidence changes except the
phase-0-2 refactor and a few implementation branches. Archival as
`archive/<date>/<branch>` tags preserves history without keeping active
branches.

## Remote branches (14) — dispositions

| Remote branch | Ahead/behind master | Unique | PR state | Disposition |
|---|---|---|---|---|
| `origin/master` | 0/0 | 0 | n/a | KEEP (default) |
| `origin/benchmark-0.3.2` | 2/389 | 2 | PR #24 MERGED | INVESTIGATE (post-merge rebuild artifact) |
| `origin/bm5-simplification-opt010-015` | 33/387 | 33 | PR #25 MERGED | INVESTIGATE |
| `origin/docs/bm3-semantic-qualification` | 4/423 | 4 | PR #21 MERGED | INVESTIGATE |
| `origin/feat/bm3-core-observability-docs` | 28/424 | 28 | PR #20 MERGED | INVESTIGATE |
| `origin/feat/openspec-legacy-specgen-optional` | 20/57 | 20 | no matching PR listed | INVESTIGATE (specgen-optional work) |
| `origin/fix/benchmark-0.2.9-stack-pin` | 2/425 | 2 | PR #19 MERGED | INVESTIGATE |
| `origin/fix/comparative-eval-0.3.2-compat` | 6/101 | 6 | PR #55 MERGED | INVESTIGATE |
| `origin/fix/comparative-eval-032-compat-test-gate` | 10/100 | 10 | PR #56 MERGED | INVESTIGATE |
| `origin/fix/open-github-issues` | 0/1 | 0 | PR #91 MERGED | Stale tracking ref; prune after approval |
| `origin/fix/pull-all-passive-auth` | 6/422 | 6 | PR #22 MERGED | INVESTIGATE |
| `origin/fix/pull-all-use-native-git-auth` | 5/421 | 5 | PR #23 MERGED | INVESTIGATE |
| `origin/herdr-overhaul-bootstrap` | 10/389 | 10 | no matching PR listed | INVESTIGATE |
| `origin/release/0.12.1` | 12/97 | 12 | PR #57 **CLOSED** (not merged) | INVESTIGATE (unique release work) |

Merged PR state does not prove the current remote tip is integrated: several
branches were likely rebased or force-pushed after the merge. Conversely,
`release/0.12.1` is closed without merge and may contain the only copy of that
release preparation. Neither case permits deletion without inspection.

## Worktrees

23 worktree entries (table in `00-repository-inventory.md`). Dispositions:

- Worktrees on merged branches: retire after confirming clean state.
- Worktrees on unique branches (`aw-gitdir-001`, `comp-001`, `h0-00`, `h0-01`,
  `lease-001`, `rel-002`, `ext-steering-sol-review`): KEEP until reviewed.
- `review-open-github-issues` is a detached HEAD; identify its commit before
  removal.

## Stashes (5) — KEEP until inspected

| Ref | Description | Date |
|---|---|---|
| `stash@{0}` | WIP on master `df0cd65` (benchmark stack 0.4.1 era) | 2026-09-25 |
| `stash@{1}` | WIP on master `0ce21d0` (0.11.8 worker protocol) | 2026-09-23 |
| `stash@{2}` | WIP on master `93f7c45` (TypeSafe SDK logging) | 2026-09-23 |
| `stash@{3}` | master: preserve configurable TypeSafe env path | 2026-09-19 |
| `stash@{4}` | refactor branch: pre-phase3 archive application | 2026-08-25 |

Stashes are unreferenced work by definition and must not be dropped as part of
branch cleanup.

## Proposed reconciliation plan (requires Gate A approval)

1. **Non-destructive (can proceed after approval):** create archive tags for
   the 33 unique branches and the unique remote branches; prune the stale
   `origin/fix/open-github-issues` tracking ref.
2. **Worktree retirement:** for each merged-branch worktree, verify
   `git status --porcelain` is empty, then remove the worktree and delete the
   branch.
3. **Deletion:** delete the 13 merged and 46 patch-equivalent branches after a
   spot check that `git diff master...<branch>` is empty or fully accounted for.
4. **Investigation:** review the 33 unique local branches and 13 unique remote
   branches; decide ARCHIVE or MERGE individually. `release/0.12.1` and the
   phase-0-2 refactor are highest priority.
5. **Stashes:** inspect each stash, decide apply/archive/drop with explicit
   approval.

## Execution record (2026-12-12, after Gate A approval)

Executed:

- Created 45 archive tags (`archive/2026-12/local/<branch>` for 33 unique local
  branches, `archive/2026-12/remote/<branch>` for 12 unique remote branches).
- Pruned the stale `origin/fix/open-github-issues` tracking ref.
- Removed 8 clean worktrees on merged branches and deleted those branches.
- Deleted 44 patch-equivalent branches that had no worktree.

Kept:

- 5 merged branches whose worktrees are dirty (`impl/contract-001-aw`,
  `impl/git-lease-001`, `impl/jenkins-benchmark-pin-luna1`,
  `impl/remove-claude-runtime-luna1`, `impl/terminal-dup-diagnosis-luna1`).
- All 33 unique local branches (tagged; triaged below).
- All 5 stashes.

After triage, the two remaining patch-equivalent worktrees (`impl/task-004`,
`review/ext-steering-sol`) were confirmed clean and retired, and their branches
deleted.

Remaining local branches: 39 (master, 5 merged branches with dirty worktrees,
33 unique branches). Remaining remote heads: 13 (master + 12). Remaining
worktrees: 13.

The 33 unique branches were triaged on 2026-12-12 (table below). The triage
labels (26 superseded/abandoned, 6 historical evidence, 1 regression
candidate, `impl/msg-005-ack-action-repair-r4`) are **provisional**. They rest on
a 20-line sample per branch plus advisory JEV/SNAP output, which is not an
independent label source. All 33 remain as branches and tags; none was deleted,
and none should be deleted on the basis of this triage alone. Each needs a
reviewer to read the diff.

## Cleanup provenance

What was checked on 2026-12-14 with read-only commands (`git tag`,
`git ls-remote`, `git merge-base --is-ancestor`, `git for-each-ref --contains`),
and what was not.

| Claim | Status |
|---|---|
| Gate A approval was given before the destructive steps | **Unverified here.** No approval record is stored in this repository; the maintainer should confirm and, if wanted, attach the record privately |
| 45 archive tags exist | **Verified** (45 local tags matching `archive/*`, all pointing at commits) |
| Archive tags are remote backups | **False.** `git ls-remote --tags origin 'archive/*'` returns none. The tags are local refs only |
| Archive tags match the recorded commit identities | **Verified** for all 33 `archive/2026-12/local/*` tags: tag target equals the tip recorded in `evidence/branch-triage.json` and equals the current local branch tip. The 12 `archive/2026-12/remote/*` tags were checked against `evidence/archive-tags.txt` (no mismatch) |
| The 33 unique local branches are recoverable if this clone is lost | **No.** None of the 33 tag targets is reachable from any remote ref, so these commits exist only in this clone. Pushing the tags (or a bundle) is a precondition before any of them is deleted |
| The 12 remote-branch tags are recoverable | **Yes**, as long as the corresponding remote heads exist: their targets are reachable from remote-tracking refs |
| Deleted merged branches are recoverable | **Verified** for the 11 distinct tips recorded for the 13 merged branches: each is an ancestor of `origin/master` |
| Deleted patch-equivalent branches are recoverable | **Weak.** Equivalence came from `git cherry` patch IDs, a heuristic. Of the abbreviated tips recorded in this document, 44 are reachable from no ref. Their objects were still present locally when checked, but only through unreachable-object retention (reflog and `git gc` policy), not through a tag or bundle. They are not backed up |
| Exact identities of the deleted patch-equivalent branches | Recorded as abbreviated 7-character tips in this document only. A full-hash manifest was not produced |
| The 5 dirty-worktree branches and the 5 stashes are intact | **Verified** for the 5 branches (still present locally) and 5 stashes (`git stash list`). Their uncommitted content was not inspected or backed up |
| Archive manifest | `evidence/archive-tags.txt` lists abbreviated tips and tag names. It is not signed or hashed, and it does not list the deleted patch-equivalent branches |

Required before further cleanup: push the archive tags or create a bundle of
all 45 targets, record full commit hashes in a manifest, and obtain a recorded
approval. Remaining unique branches are not to be deleted on JEV/SNAP output or
the provisional triage above.

## Unique-branch triage (2026-12-12)

Deterministic Git evidence first, then JEV and SNAP as independent advisory evaluators on the same 33-branch state and questions. Machine-readable register: `evidence/branch-triage.json`. Semantic answers are advisory; dispositions are based on source and history inspection.

| Branch | Date | Added in master | Removed still in master | JEV | SNAP | Disposition | Conf |
|---|---|---|---|---|---|---|---|
| `chore/rel-002-security-closeout` | 2026-10-01 | 0/20 | 0/0 | valuable_unmerged (0.50) | valuable_unmerged (0.77) | **abandoned_superseded** | high |
| `fix/evidence-001-patch-capture` | 2026-10-15 | 0/0 | 0/0 | abandoned_superseded (0.52) | abandoned_superseded (0.53) | **abandoned_superseded** | high |
| `fix/open-github-issues` | 2026-12-07 | 18/20 | 1/20 | insufficient_evidence (0.42) | regression_fix (0.54) | **abandoned_superseded** | high |
| `fix/prompt-pack-continuation-recovery` | 2026-08-29 | 20/20 | 1/7 | abandoned_superseded (0.76) | abandoned_superseded (0.97) | **abandoned_superseded** | high |
| `impl/aw-gitdir-001` | 2026-08-30 | 11/20 | 1/3 | regression_fix (0.43) | regression_fix (0.87) | **abandoned_superseded** | high |
| `impl/benchmark-man-page-20260801` | 2026-08-02 | 0/20 | 0/1 | valuable_unmerged (0.72) | valuable_unmerged (0.77) | **abandoned_superseded** | high |
| `impl/comp-001` | 2026-08-30 | 17/20 | 1/5 | valuable_unmerged (0.39) | regression_fix (0.58) | **abandoned_superseded** | high |
| `impl/h0-00` | 2026-09-17 | 4/20 | 0/3 | abandoned_superseded (0.84) | abandoned_superseded (0.70) | **historical_evidence** | high |
| `impl/h0-00-retry3` | 2026-09-18 | 4/20 | 0/0 | abandoned_superseded (0.55) | abandoned_superseded (0.91) | **historical_evidence** | high |
| `impl/h0-00-retry4` | 2026-09-18 | 4/20 | 0/0 | abandoned_superseded (0.47) | abandoned_superseded (0.93) | **historical_evidence** | high |
| `impl/h0-01` | 2026-09-17 | 14/20 | 0/3 | insufficient_evidence (0.48) | abandoned_superseded (0.58) | **historical_evidence** | medium |
| `impl/hard-002-rerun-20260726` | 2026-07-26 | 0/20 | 1/20 | insufficient_evidence (0.38) | valuable_unmerged (0.60) | **abandoned_superseded** | high |
| `impl/hard-005` | 2026-07-26 | 9/20 | 5/20 | valuable_unmerged (0.45) | valuable_unmerged (0.68) | **abandoned_superseded** | high |
| `impl/hook-dogfood-001` | 2026-07-26 | 15/20 | 3/18 | insufficient_evidence (0.48) | valuable_unmerged (0.59) | **abandoned_superseded** | high |
| `impl/lease-001` | 2026-08-30 | 18/20 | 0/4 | insufficient_evidence (0.50) | valuable_unmerged (0.63) | **abandoned_superseded** | high |
| `impl/msg-001-acceptance-r4` | 2026-07-29 | 9/20 | 0/3 | valuable_unmerged (0.29) | valuable_unmerged (0.54) | **abandoned_superseded** | medium |
| `impl/msg-001-acceptance-repair-r3` | 2026-07-29 | 9/20 | 0/3 | abandoned_superseded (0.58) | abandoned_superseded (0.47) | **abandoned_superseded** | medium |
| `impl/msg-005-ack-action-repair-r4` | 2026-08-01 | 1/20 | 14/20 | abandoned_superseded (0.35) | valuable_unmerged (0.43) | **regression_candidate** | medium |
| `impl/msg-005-closeout-r2` | 2026-08-01 | 1/20 | 12/20 | abandoned_superseded (0.63) | valuable_unmerged (0.50) | **abandoned_superseded** | high |
| `impl/msg-005-restart-reconstruction` | 2026-07-31 | 1/20 | 12/20 | abandoned_superseded (0.73) | valuable_unmerged (0.54) | **abandoned_superseded** | high |
| `impl/msg-005-review-fix-r3` | 2026-08-01 | 1/20 | 14/20 | abandoned_superseded (0.49) | valuable_unmerged (0.44) | **abandoned_superseded** | high |
| `impl/msg-005-status-repair` | 2026-07-31 | 1/20 | 12/20 | abandoned_superseded (0.65) | valuable_unmerged (0.41) | **abandoned_superseded** | high |
| `impl/orch-cli-entrypoints-20260802` | 2026-08-02 | 1/20 | 1/1 | insufficient_evidence (0.51) | valuable_unmerged (0.84) | **abandoned_superseded** | high |
| `impl/proc-001-r1` | 2026-07-28 | 12/20 | 0/0 | insufficient_evidence (0.33) | valuable_unmerged (0.53) | **abandoned_superseded** | medium |
| `impl/proc-005` | 2026-07-28 | 0/20 | 11/13 | valuable_unmerged (0.34) | valuable_unmerged (0.73) | **abandoned_superseded** | high |
| `impl/proc-005-interactive-r3` | 2026-07-28 | 0/20 | 11/13 | abandoned_superseded (0.53) | valuable_unmerged (0.70) | **abandoned_superseded** | high |
| `impl/proc-005-operator-enforcement-r2` | 2026-08-01 | 0/20 | 4/7 | valuable_unmerged (0.41) | valuable_unmerged (0.71) | **abandoned_superseded** | medium |
| `impl/rel-009-jenkins-post-commit-r2-20260802` | 2026-08-02 | 1/20 | 3/8 | insufficient_evidence (0.41) | valuable_unmerged (0.88) | **abandoned_superseded** | high |
| `refactor/phase0-2-checkpoint4-20260824` | 2026-08-25 | 9/20 | 0/20 | abandoned_superseded (0.84) | abandoned_superseded (0.97) | **abandoned_superseded** | high |
| `refactor/phases8-9` | 2026-08-29 | 3/20 | 10/20 | insufficient_evidence (0.54) | valuable_unmerged (0.65) | **abandoned_superseded** | medium |
| `review/h3-00` | 2026-09-18 | 2/20 | 0/1 | valuable_unmerged (0.77) | valuable_unmerged (0.84) | **historical_evidence** | high |
| `review/h3-00-retry2` | 2026-09-18 | 11/20 | 0/1 | abandoned_superseded (0.49) | abandoned_superseded (0.89) | **historical_evidence** | high |
| `terra/jenkins-011-test-migration` | 2026-09-20 | 10/20 | 4/20 | insufficient_evidence (0.60) | valuable_unmerged (0.48) | **abandoned_superseded** | medium |

Interpretation:

- `regression_candidate` means master lacks functions the branch adds and still contains code it deletes; it needs review, not automatic merge.
- `abandoned_superseded` means the branch content is already represented in master, targets a removed architecture, or is a retry/evidence checkpoint.
- `historical_evidence` means handoff/qualification artifacts for a retired integration; preserve, do not merge.
- JEV and SNAP gave the same top choice on 16/33 branches. This is agreement between the two services only; it is not accuracy, because no independent labels exist. The `Disposition` column was set from source and history inspection of sampled lines and is itself provisional (see above). Neither service output is a basis for deleting a branch.
- Specific cases checked against deterministic evidence: `fix/open-github-issues` is deterministically superseded (its PR #91 is merged; 18/20 sampled added lines are in master), and the two services disagreed about it (JEV insufficient_evidence 0.42, SNAP regression_fix 0.54). `impl/msg-005-ack-action-repair-r4` was the only `regression_candidate`; JEV and SNAP assigned it abandoned_superseded (0.35) and valuable_unmerged (0.43) respectively.
