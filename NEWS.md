# fisheries-workflow-demo NEWS

## 1.16.0 (2026-12-14)

- CPUE index B now assumes 1% a year effort creep: each hook counts as 1%
  more effective than a hook set a year earlier. Index B falls faster than
  index A (log-linear trend -4.2% a year against -3.0%), so the B
  assessments now differ visibly from the A ones (B1 K 8.7% below A1, B/K in
  2021 0.40 against 0.50). Index A and every job upstream of `cpue_b` give
  the same results as 1.15.2. The rate is a fixed job setting and is shown
  in the Analysis settings.
- Assessment summary and report: overlaid B/K and biomass paths for A1, A2,
  B1 and B2, a panel of percent differences from A1, and a table of K,
  B/K in 2021 and MSY with their differences from A1. Each single
  assessment states its index, growth rate and key results in one sentence.
- MSE: rule notes show median catch and B/K with 10-90% bands and the
  limit line; the summary and report compare the rules in one trade-off
  table (mean and median catch, catch variability, share of trials above
  the limit every year, final B/K). Prepare MSE lists the operating models.
  Rule settings and the MSE seed are unchanged; MSE numbers move only
  because index B changed.
- New offline archive `fisheries-workflow-offline-1.16.0.zip`.
