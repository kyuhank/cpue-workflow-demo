# Checks of version 1.15.2 (14 December 2026)

Version 1.15.2 (commit dafc031) uses the same analysis code as version 1.15.1 and gives
identical numerical outputs; only interface and progress-message wording changed. The update
checks run at 1.15.1 are in `../checks-1.15.1-20261214/SUMMARY.md`.

## Reproduction from the archive

`make reproduce`, run from `fisheries-workflow-offline-1.15.2.zip`
(sha256 70b656b1a1f05c85e173ecbdbc84d773e343f6e0caf8276a76b0969a09045fdd):

- exit 0; "22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic exceptions)";
- 22 PDF reports rebuilt; wall time 111.5 s;
- the archive checksum was checked again afterwards and was unchanged;
- jobs ran with `--network none --pull never`; R, Make, Docker and the images were already installed.

Full log: `reproduce.log`.

## Live baseline

`scripts/check-live.R --mode execute --case baseline` against commit dafc031 passed
(GitHub Actions run 49212309498). The check compares the downloaded records, output, source
and PDF checksums with the published result.

## Supplement Figure S1

Recaptured from `docs/offline.html` of dafc031 (1280 x 720 CSS px, scale 3.4,
"View example"). Panel (c) now reads "Software image"; panel (b) shows "Run 16 (round 1)"
and "Run 21 (round 1)" without "Job NN" labels.
