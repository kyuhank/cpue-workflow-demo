# Hosted checks on main 289e511 (version 1.15.1), 2026-12-14

`scripts/check-live.R` (create, then execute baseline, growthupdate, msebuffer in one reader session), expected commit 289e5110acdf9b9e764e2487a29fdef7864368d6, paper-api unchanged since 0ab1c96 (no supabase or cloud/config.json change).

| Case | GitHub run | Jobs run | Result |
|---|---|---|---|
| baseline | 49209319460 | 22 | passed |
| growthupdate (A2, B2 growth 0.30 to 0.35) | 49210103159 | 10 (12 kept) | passed; MSE preparation waited for the assessment handover |
| msebuffer (80% to 60%) | 49210754422 | 3 (19 kept) | passed |

Run labels in the hosted baseline follow start order on the runner and differ slightly from the saved local example (e.g. assessment_a1 Run 11 hosted, Run 10 local). GitHub deletes live-run logs after each session; report.json and case.json are kept here.
