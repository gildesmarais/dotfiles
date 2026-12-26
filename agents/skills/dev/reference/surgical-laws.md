# Surgical laws

Load on tests, dual delivery paths, acceptance, bulk data, version bumps.

- Test flight height: pure unit for domain/math, focused fakes for components, real I/O for integration; frontend: real DOM/a11y via `chrome-devtools` over mocks. Test friction diagnoses a seam defect.
- Introducing or widening a dual delivery path for one derived fact → discriminating parity (or failure-matrix) test before cutover.
- File-writer tests compare raw contents (never displayed values) before and after on real-file copies, including what must stay unchanged.
- Acceptance names observable outcomes, not internal field inventories.
- Claims about imported data (newest, complete) come from its mtimes and cell values, not names; derive gaps from rows and say so.
- Dry-run a bulk prune, merge, or rewrite; list what it destroys: emptied containers, chained merge targets (resolve to a fixed point), case-colliding names; verify after.
- A version bump includes its release notes' migrations.
