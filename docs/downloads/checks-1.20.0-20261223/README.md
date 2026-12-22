# Checks of version 1.20.0 (23 December 2026)

Version 1.20.0 (release commit 293f9b6) changes code layout and documentation
only: R lines wrapped at 120 characters, a folder map, a script guide, shorter
READMEs and job guides in the analysis repositories, `make test`, and a job
runner that loads the R files each repository's `SOURCE.json` declares. No
calculation code changed. The analysis repositories are pinned at cpue 14e9cda,
assessment 915bdb0 and mse 09818e3 (merged into each main without change). Run
records name coordinator commit 09491bc.

## Same results as 1.19.0

A fresh 22-job run in Docker gave `output.json` files byte-identical to the
1.19.0 saved example for every job. `output-sha256.txt` lists each checksum and
"same" for all 22. The same was found before the release, at the tidied code,
in process mode on two HTCondor batch clusters.

## Reproduction from the archive

`make reproduce`, run from `fisheries-workflow-offline-1.20.0.zip` (sha256
61964bae947f88c8af359d7b861763c0450762cc574872695c97e844a1abdb51): exit 0;
"22 numerical outputs agree (relative 1e-8; absolute 1e-9; recorded diagnostic
exceptions)"; all 22 rerun `output.json` files were byte-identical to the saved
ones; the archive checksum was unchanged afterwards. Jobs ran in Docker with no
network and no image pulls. Log: `reproduce.txt`.

The same archive was reproduced on two HTCondor batch clusters with
`PAPER_RUNTIME=process`, inside the published image
(`ghcr.io/pacificcommunity/fisheries-workflow@sha256:9dea950a…`), one job per
cluster: exit 0 and "22 numerical outputs agree" at both, in 70 s and 118 s.
In this mode the records say the image was declared by the job, not verified.

## Other checks

`make check` (on a batch cluster, inside the published image),
`scripts/check-reports.py`, `scripts/check-mse.py`, `scripts/check-diagram.py`
and `scripts/check-strata.py` passed. `make test` passed in each analysis
repository.

The live service needs no update for this version: live runs check out `main`
of this repository when they start, and the hosted function is unchanged.

The 1.19.0 archive and its check record (`../checks-1.19.0-20261222/`) stay in
place.

## Evidence files

- `output-sha256.txt`: SHA-256 of each job's `output.json` in the 1.20.0 saved
  example, and whether it equals 1.19.0.
- `reproduce.txt`: the log of `make reproduce` from the 1.20.0 archive.
- `htcondor/`: the batch job script and, for each of the two sites, the job
  information and the last lines of `make reproduce` in process mode. Machine
  names are removed.
