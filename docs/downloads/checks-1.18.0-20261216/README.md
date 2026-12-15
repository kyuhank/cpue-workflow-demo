# Checks of version 1.18.0 (16 December 2026)

Version 1.18.0 (commit 2e3bb21) renames the demo Traceable CPUE Workflow and
moves it to the renamed repositories: `cpue-workflow-demo` and the analysis
repositories `cpue-workflow-cpue` (4009d90), `cpue-workflow-assessment`
(f878209) and `cpue-workflow-mse` (c4e21b4). The analysis commits change only
links in READMEs and `SOURCE.json`; the R code is unchanged. Run records name
coordinator commit 2a2a0b4. A fresh 22-job run gave `output.json` files
byte-identical to version 1.17.0 for every job.

## Reproduction from the archive

`make reproduce`, run from `fisheries-workflow-offline-1.18.0.zip` (sha256
d29a04739c4275c61d49bbb3b7745f5e6d3ea8a9c305ec63a8c7266f39547bc4): exit 0;
"22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; 22 PDF reports rebuilt; the archive checksum was unchanged
afterwards. Log: `reproduce.txt`.

## Live baseline

`scripts/check-live.R --mode execute --case baseline` against commit 2e3bb21
passed (GitHub Actions run 49623563455). This run went through the renamed
repository and the redeployed live service. The check compares the downloaded
records, output, source and PDF checksums with the published result.

## CPUE A effort filter, local run

Same steps as for version 1.16.0 (baseline, then `min_hooks_a` 1,000,000 with
`--start cpue_a` in the same output folder): 14 jobs reran and 8 kept their run
records; cpue_a used 127 records and excluded 5. `filter/results.json` equals
the 1.17.0 result (`../checks-1.17.0-20261215/filter/results.json`) in every
field. `filter/state-filter.json` is the workflow state after the filter run.

## Other checks

`make check` passed (payload 14,478,870 bytes, budget 14,500,000).
`scripts/check-reports.py` and `scripts/check-mse.py` passed.

## Supplement Figure S1

Not recaptured. The figure shows the 1.16.0 page. Since then the interface
changed only in its title and links; `app/style.css` and the panel drawing code
are unchanged.
