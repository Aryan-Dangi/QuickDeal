# Project progress log

## Before 2026-12-21
- **Part A:** A1/A2 done by the trainee. A3 to A11 were built, deployed and verified with Claude Code, and A12 was validated against PlayArena. See `docs/PART_A_SUMMARY.txt`.
- **Part B:** B1 to B9 built in `C:\SalesforceProjects\quickdeal-orders` (Python + SQLite), 29 tests, 14 commits. See `quickdeal-orders/docs/PART_B_SUMMARY.md`.

## 2026-12-21 session
1. Re-read the PDF and both summaries. Audited the org, both repos and the tests (`PROJECT_AUDIT_BEFORE_EXECUTION.md`).
2. Found no Java/MySQL implementation. Kept Python + SQLite (D1).
3. **A1/A2:** added `scripts/apex/a1_a2_checks.apex`, ran it and saved `evidence/A1_A2_checks.txt`. All values match the PDF.
4. **A4:** added `classes/QuickDealSecurityTest.cls`, five runAs + USER_MODE tests:
   - Meera can't edit Discount %, but can edit other fields.
   - Meera can't delete her order.
   - Karthik saves Discount 12 on Meera's order.
   - Ravi has read-only access to a manually shared order.
   The first deploy failed on a sharing-rule assertion (D7). The fixed version deployed with 5/5.
5. **A12:** check-only validation of the full manifest against QuickDeal: 83/83 components, 10/10 tests.
6. Full Apex run: 15/15, coverage 98-100%. Part B: 29/29.
7. **Part B init:** re-tested and still blocked (D4).
8. Created `submission/` with the tracking files and an evidence tree. Masked the org username in the evidence (D9).
9. Wrote `FINAL_SUBMISSION_REPORT.md`.

## Open
See "Outstanding manual tasks" in `FINAL_SUBMISSION_REPORT.md`.
