# Surgical laws

Load when introducing or changing tests, dual delivery paths, acceptance criteria, bulk data, or version bumps.

- Test flight height: pure unit for domain/math, focused fakes for components, real I/O for integration; frontend: real DOM/a11y via `chrome-devtools` over mocks. Test friction diagnoses a seam defect.
- Introducing or widening a dual delivery path for one derived fact → discriminating parity (or failure-matrix) test before cutover.
- Acceptance names observable outcomes, not internal field inventories.
- Claims about imported data (newest, complete, has links) come from the data (mtimes, cell values), not names or labels; derive what it lacks from rows and say so.
- Dry-run a bulk prune, merge, or rewrite first and list what it destroys: emptied containers, chained merge targets (resolve to a fixed point), case-colliding names; verify after.
- A version bump carries out the migrations its release notes announce, in the same change.
