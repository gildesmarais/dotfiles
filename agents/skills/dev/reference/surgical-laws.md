# Surgical laws

Load on tests, dual delivery paths, acceptance, bulk data, version bumps.

- Test flight height: integration first, cheapest real layer (real transport, claimed-format fixtures); units only for domain math, not duplicating integration coverage; fakes keep the real contract; UI tests golden paths. Test friction diagnoses a seam defect.
- Introducing or widening a dual delivery path for one derived fact → discriminating parity (or failure-matrix) test before cutover.
- File-writer tests diff raw contents of real-file copies before and after, including what must stay unchanged.
- Acceptance names observable outcomes, not internal field inventories.
- Claims about imported data (newest, complete) come from its mtimes and cell values, not names; derive gaps from rows and say so.
- Dry-run a bulk prune, merge, or rewrite; list what it destroys: emptied containers, chained merge targets, case-colliding names; verify after.
- A version bump includes its release notes' migrations.
