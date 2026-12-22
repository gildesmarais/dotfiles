# Delivery close-out (`close-out`)

Report shipped value up and leave the board true. Input: the Delivery Ledgers of the work (one PR or a whole project). Run once the work is merged or cut, unasked. The board owner's organisation wins: reuse the tracker's board, labels, Status field and hierarchy (`SKILL.md` Shared prep); never invent new ones.

## Steps

1. **Value record:** one issue in the repo that holds the shipped PRs (cross-repo work: on its parent issue).
   - Title: the outcome.
   - Body: every PR linked; measured gains (before → after, only numbers from gates or Ledgers); defects found along the way; accepted gaps and drops.
   - Label `report-delivery`; missing → create it ("Delivery close-out: what shipped and its measured value").
   - On the board, done Status, closed as completed.
   - A goal issue exists → comment there, label it and close it instead of filing a new one.
2. **Follow-ups:** one open issue per residual or debt with a dated trigger (for example a prerelease pin): the tracker's admission label, on the board at the not-started Status, linked from the value record.
3. **Statuses:** every issue the work touched moves to the Status matching its real state (Status lifecycle). Verify by re-query (GitHub: `gh project item-list`); never trust board automation.

Outward prose follows `communication/reference/outward-text.md`.

## Done when

Value record closed on the board; follow-ups open at the not-started Status and linked; re-query shows every touched issue at its true Status. Report the value record and follow-up links.
