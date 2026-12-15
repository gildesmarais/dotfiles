# Conflicts

Make the PR mergeable onto base, preserving intent on both sides.

## Sequence

1. `gh pr view <pr> --json number,url,headRefName,baseRefName,mergeable,headRefOid`; `git fetch origin <base> <head>`; `git checkout <head>`.
2. Strategy: merge base into head for a pushed branch; rebase only a never-pushed branch or on ask.
3. Per conflicted path classify `ours` | `theirs` | `blend` | `needs-user`; prefer a blend keeping base correctness and branch intent. Never drop migrations, public API, or tests from either side without saying why. Genuine product fork → abort, restore clean tree, ask.
4. `git add <paths>` then `git rebase --continue` (repeat) or `git commit`; run the cheapest relevant gate.
5. Push: merge → regular push; rebase → `git push --force-with-lease` (only the cases in step 2).

**Done when** `gh pr view <pr> --json mergeable,mergeStateStatus` shows mergeable (or blocked only by CI).

No `git reset --hard` or force without lease, except recovering a failed rebase with user approval. Leave **fix-ci**/**resolve** to the unblock chain.
