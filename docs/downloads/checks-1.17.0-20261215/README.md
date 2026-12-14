# Checks of version 1.17.0 (15 December 2026)

Version 1.17.0 (commit dd709bb) renames the demo CPUE Trace, rewrites the
README and job guides, lays out the R code in the tidyverse style and removes
unused model code. The analysis repositories are unchanged (cpue 4914440,
assessment 7d532c7, mse c674419). A fresh 22-job run gave `output.json` files
byte-identical to version 1.16.0 for every job.

## Reproduction from the archive

`make reproduce`, run from `fisheries-workflow-offline-1.17.0.zip` (sha256
ca2dbbd76d7de08a1f094c716a7d43e57f29767df7a16fd81bd3c207843a64de): exit 0;
"22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; 22 PDF reports rebuilt; the archive checksum was unchanged
afterwards. Jobs ran with `--network none --pull never`; R, Make, Docker and the
images were already installed. Log: `reproduce.txt`.

## Live baseline

`scripts/check-live.R --mode execute --case baseline` against commit dd709bb
passed (GitHub Actions run 49310706891). The check compares the downloaded
records, output, source and PDF checksums with the published result.

## CPUE A effort filter, local run

Same steps as for version 1.16.0 (baseline, then `min_hooks_a` 1,000,000 with
`--start cpue_a` in the same output folder): 14 jobs reran and 8 kept their run
records; cpue_a used 127 records and excluded 5. Every field of
`filter/results.json` equals the 1.16.0 result
(`../checks-1.16.0-20261214/filter/results.json`), including the byte-identity
of the cpue_a, prepare_a, assessment_a1 and assessment_a2 outputs with the
1.15.1 filter run. `filter/state-filter.json` is the workflow state after the
filter run.

## Supplement Figure S1

Not recaptured. The figure shows the 1.16.0 page. Since 1.16.0 the interface
changed only in the page title (`app/index.html`); `app/*.js` and
`app/style.css`, which draw the panels, are unchanged.
