# git-fix-privacy redesign

This is a proposal, not a description of the current command. The existing
script uses `git filter-branch`, fetches, can force-push, and expires reflogs
and prunes objects. Do not rely on it for the safety guarantees below.

## Objective

Replace explicitly matched author and/or committer identities across a selected
set of refs, preserving the commit graph and repository content. Rewriting an
ancestor changes every descendant's object ID, so all selected branches and
tags must move together. Never push, fetch, prune, expire reflogs, or alter the
user's Git identity configuration as part of this operation.

## Interface

Require `--new-name`, `--new-email`, and an explicit match using `--old-name`,
`--old-email`, or `--commit`. Support `--identity author|committer|both`,
`--all-matches`, and `--ignore-email-case`. Match name and email independently
on each selected identity; when both criteria are supplied, both must match.
Validate the new email before operating.

Select refs with `--refs HEAD|branches|tags|all`, repeatable `--ref`, and
`--exclude-ref`. `all` includes local branches, remote-tracking refs, and
tags. Reject unsupported object types and implicit refs outside these
namespaces. Preserve symbolic refs; detached HEAD requires an explicit ref.

Provide `--dry-run`, `--plan FILE`, `--backup NAME`, `--no-backup` with an
additional explicit opt-in, `--yes`, `--force`, and `--keep-signatures`.
Require explicit confirmation for destructive or remote-impacting actions.

Traditional branch replay is opt-in via `--rebase-branches` or repeatable
`--rebase-ref`; provide `--onto`, `--rebase-merges`, `--rebase-strategy`,
`--no-rebase-checkout`, `--rebase-continue`, and `--rebase-abort`. Identity
rewriting alone must not invoke a traditional rebase.

## Transaction

1. Lock the repository and reject dirty or unsuitable states, in-progress Git
   operations, unreadable objects, missing engine, and inadequate backup space.
2. Resolve and snapshot selected refs, including direct objects, peeled
   commits, tip trees, and symbolic targets. Reject concurrent ref changes.
3. Plan the affected identities, descendant commits, refs, and signatures.
   Dry runs must leave refs, objects, and worktree unchanged.
4. Confirm and create recoverable backups and a transaction journal.
5. Rewrite identities and descendants parent-first, preserving trees, message
   bytes, dates, encodings, parent order, and safe unrelated headers. Record
   the complete old-to-new commit map and remove invalid signatures with a
   warning, or reject affected signed objects with `--keep-signatures`.
6. If requested, replay branch-only work onto the mapped upstream or `--onto`
   base in isolated worktrees. Detect duplicate commits and require explicit
   merge handling. Persist conflict state and allow continue or abort without
   publishing any refs or disturbing the user's worktree.
7. Recreate annotated and nested tags with mapped targets, preserving safe
   metadata and removing invalid signatures. Lightweight tags point directly
   to mapped commits.
8. Verify rewritten objects, then update all concrete refs in a single
   `git update-ref --stdin` transaction with expected old values. Verify the
   published refs; on failure, restore them with guarded updates.
9. Keep backups until explicitly cleaned up. Provide a reviewable rollback
   script guarded by expected new ref values and a force-push plan with
   explicit source, destination, and expected remote tips.

Use `git filter-repo` or a purpose-built Git object and transaction engine;
never fall back to `git filter-branch`. A missing engine must be reported with
installation guidance and exit status 6.

## Verification and coverage

Compare old and new object contents, not just command exit status: trees,
messages, dates, matching identities, mapped parent order and topology, commit
counts, tags, symbolic refs, and clean worktree. Check connectivity with
`git fsck --connectivity-only`. For explicit rebases, verify the mapped base,
replay entries, and absence of duplicate ancestry. Report a concise checklist.

Integration coverage must include a rewritten root shared by multiple branches,
remote-tracking refs, a merge, lightweight and annotated tags, and a signed
tag; dry-run, rollback, explicit backup cleanup, and absence of the old
identity from selected reachable history. Cover independent author and
committer matching, non-root and disconnected histories, octopus merges,
nested tags, concurrent ref changes, transaction failures, dirty or in-progress
repositories, signed-object policy, rebase conflicts and continuation,
duplicate cherry-picks, and upstream/`--onto` behavior.

The redesign is not complete until these behaviors are implemented, tested,
and documented, including coordinated force-pushes, rollback, conflict
recovery, and the limits of rewriting forks, clones, caches, and external
systems.
