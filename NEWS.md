# cpue-workflow-demo NEWS

## 1.22.0 (2026-12-23)

- Jobs run in `fisheries-workflow` v1.3
  (`sha256:95bed2c974a17ab026f63f973da2a71ecd18e3a79aa90a84e7b32dc6888b6e30`):
  R 4.6.2, RTMB 3.0, TMB 1.9.27, RcppEigen 0.5.0.1-1, Matrix 1.7-8,
  jsonlite 2.1.0 and Quarto 1.11.10 (Typst 0.15.1), all current on
  2026-12-23. Version 1.21.0 used v1.1 (R 4.6.0, RTMB 2.0, TMB 1.9.25,
  Quarto 1.9.37). Analysis repositories: cpue 15c995b, assessment 5dd070c,
  mse b3c67c5 (only `runtime.json` changed). All 22 `output.json` files are
  byte-identical to 1.21.0.
- Checked with current coordinator packages: jsonlite 2.1.0, digest 0.6.39,
  DBI 1.4.0 and RSQLite 3.54.1 on R 4.6.2.
- `make check` now fails when a job guide links to a commit other than the
  pinned one (`scripts/pin-guide-links.py --check`); the guides had kept the
  1.21.0 commits.

## 1.21.0 (2026-12-23)

- New workflow setting `effort_creep_b`: the effort creep that CPUE analysis B
  assumes (0, 0.005, 0.01 or 0.02 a year; default 0.01). It was fixed in code;
  a change now reruns CPUE B and the jobs that use index B only.
  The live check sends only the settings the hosted service accepts; the
  hosted coordinator takes the rest from its saved state or its defaults.
- `scale/`: a scale test that runs the workflow at all 144 combinations of the
  supplied settings and checks reruns, run records and a one-byte tamper.
- Job reports read more like an analyst's notes (analysis repositories cpue
  f53975a, assessment ab61f8e, mse 5236021). CPUE notes give the lowest year
  and the last year's change, iterations and residual degrees of freedom.
  Assessment notes give B/K at the start of the next year, harvest rate over
  r/2, the log-index sum of squares, catch against MSY and a runs test of the
  residuals; the comparison says when the fit cannot tell the two r values apart. MSE tables are split by growth
  scenario, use AAV and give trial counts beside percentages. Data notes name the extracted
  strata and the number of strata fished per year. Plumbing lines and repeated
  caveats removed. Only report text changed: all 22 `output.json` files are
  byte-identical to 1.20.0.

## 1.20.0 (2026-12-23)

- Code layout: R lines wrapped at 120 characters in the coordinator and the
  analysis repositories; folder map in README; `scripts/README.md` lists every
  script. Unused files removed (`diagnostics/`, two one-off page scripts).
- Analysis repositories (cpue 14e9cda, assessment 915bdb0, mse 09818e3): shorter
  READMEs and job guides, `make test`, and the job runner loads the R files that
  `SOURCE.json` declares. No calculation code changed: all 22 `output.json`
  files are byte-identical to the 1.19.0 saved example.

## 1.19.0 (2026-12-22)

- Reports: statements corrected and computed from the saved results (the
  constant-catch rule and its 40% harvest limit, the reference catch against
  MSY, the effect of effort creep and of the growth rate); repeated text and
  the diagonal mark removed; the CPUE report plots the relative indices; the
  MSE catch axis follows the data.
- Data guide: the rule for the six cell-quarter strata is stated, with the two
  left out; the catch area, data notice and masking follow the WCPFC notes.
- Page: one name for each job, taken from `workflow/jobs.json`; "Run record"
  and "Event log" labels; plain About page; version history link.
- HTCondor and other batch clusters: `PAPER_RUNTIME=process` runs each job as a
  process inside the pinned image when the coordinator itself runs in that image;
  run records say the image was declared, not verified. See OFFLINE.md, "Running
  on a batch cluster".
- Offline copy: the image pull step is given in README, OFFLINE.md and
  START-HERE.
- Archives of versions 1.10.0 to 1.18.0, with their SHA-256 files, moved from
  the site to the GitHub release `archives-1.10-1.18`
  (<https://github.com/kyuhank/cpue-workflow-demo/releases/tag/archives-1.10-1.18>),
  so the site stays well under the GitHub Pages size limit.
- Results are unchanged: every job's `output.json` is the same as in 1.18.0.

## 1.18.0 (2026-12-16)

- The demo is now called Traceable CPUE Workflow. The repositories are renamed
  to `cpue-workflow-demo`, `cpue-workflow-cpue`, `cpue-workflow-assessment` and
  `cpue-workflow-mse`, and the site moves to
  <https://kyuhank.github.io/cpue-workflow-demo/>. Old GitHub links redirect;
  old site links do not.
- The source pins name the renamed analysis repositories.
- Results are unchanged: every job's `output.json` is the same as in 1.17.0.

## 1.17.0 (2026-12-15)

- The demo is now called CPUE Trace. Repository names and links are unchanged.
- README, ADAPT.md, the job guides and the live-run notes are rewritten in
  plainer words. The README links the current offline copy.
- The R code is laid out in the standard tidyverse style, and the old
  in-repository model code (`workflow/r/`), unused since the calculations moved
  to the three analysis repositories, is removed.
- Results are unchanged: every job's `output.json` is the same as in 1.16.0.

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
