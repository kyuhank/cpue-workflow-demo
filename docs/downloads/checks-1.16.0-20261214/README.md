# Checks of version 1.16.0 (14 December 2026)

Version 1.16.0 (commit 95d66c7) adds an assumed effort creep of 1% per year to CPUE index B
and redesigns the PDF reports. Outputs of the A path (submission, qc, database, extract,
cpue_a, prepare_a, assessment_a1, assessment_a2) are byte-identical to version 1.15.2.

## Reproduction from the archive

`make reproduce`, run from `fisheries-workflow-offline-1.16.0.zip` (sha256 1af9b89b6f44690f256e027b98b569ddceec14cc326ac3042a77e88cfc9bd311):
exit 0; "22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; 22 PDF reports rebuilt; the archive checksum was unchanged afterwards. Jobs ran
with `--network none --pull never`; R, Make, Docker and the images were already installed.
Log: `reproduce.txt`.

## Live baseline

`scripts/check-live.R --mode execute --case baseline` against commit 95d66c7 passed
(GitHub Actions run 49285600360). The check compares the downloaded records, output, source
and PDF checksums with the published result.

## CPUE A effort filter, local run

Settings as in `../checks-1.15.1-20261214/SUMMARY.md` (baseline, then `min_hooks_a`
1,000,000 with `--start cpue_a` in the same output folder). 14 jobs reran and 8 kept
unchanged run records. The new outputs of cpue_a, prepare_a, assessment_a1 and assessment_a2
are byte-identical to those of the 1.15.1 filter run, so the index and assessment changes
reported there also hold for 1.16.0.

Files in `filter/`: `results.json` (jobs rerun and kept, SHA-256 of each job's `output.json`
before and after, cpue_a records used 127 and excluded 5, K and final B/K of the four
assessments, and the comparison with the 1.15.1 filter run), written by
`python3 -I filter/summarise.py OUT-baseline OUT ../checks-1.15.1-20261214/checksums-cpue-update.json results.json`,
which compares every file of each job folder by SHA-256; `state-filter.json` is the
workflow state after the filter run (round 2).

## Supplement Figure S1

Recaptured from `docs/offline.html` of 95d66c7 (1280 x 720 CSS px, scale 3.4,
"View example").
