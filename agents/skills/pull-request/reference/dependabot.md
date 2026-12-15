# Dependabot

Assess a Dependabot PR and clear fallout; never approve, rewrite, or amend bot commits.

1. **Risk** — PR body, release-note links, lockfile/manifest hunks only. Label: `routine` (patch/minor, no break signals) | `major` | `security` | `needs-user`.
2. **Blockers** — conflicts: `@dependabot rebase` if no manual commits, else **conflicts**. Failing CI: **fix-ci** commits on top with `[dependabot skip]` in subjects.
3. **Report** — label + rationale, CI/conflict status, manual commit hashes, **Approve-ready: yes | no | conditional** + what a human verifies. Merge only per narrow-patch merge.
