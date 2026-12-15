# Fix CI

Repair failing GitHub Actions on a PR. "Why is CI failing?" without a fix ask → report only, no push.

## Sequence

1. **Target** — `gh pr view <pr> --json number,url,headRefName,baseRefName,headRefOid,statusCheckRollup`. From a run URL: `gh run view <id> --json databaseId,headBranch,url,conclusion` → `gh pr list --head <branch> --json number,url`.
2. **Isolate** — `gh pr checks <pr> --json name,state,bucket,link,workflow`; act only on `bucket` `fail`/`cancel`. Still running → **CI wait**.
3. **Logs** — `gh run view <run-id> --job <job-id> --log-failed`, capped to the failing step/shard; no artifact zips unless unavoidable; never echo secrets/tokens.
4. **Classify** — `caused-by-pr` → fix on PR branch | `flake` → re-run failed jobs once if known-flake, else note and stop | `infra`/`unrelated` → report, no product fix | `needs-user` (auth, secrets, product intent) → ask.
5. **Fix** — repro and pass locally (**Push gate**); no repro → report. Conventional Commit; push. No force-push without user consent.
6. **Watch** — **CI wait** (SKILL.md); report. Flake persisting after one re-run → hand to user.

**Done when** CI wait exits 0, or the cause is classified and reported.

Never rewrite unrelated history or Dependabot's commits (`dependabot` **triage**).
