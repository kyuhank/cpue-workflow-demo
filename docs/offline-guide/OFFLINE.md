# Repeat a saved run

## Local run

The local runner performs the same jobs as Live run, using your computer's Docker
engine. It supports the same data-year, growth and catch-buffer settings, job or
workflow execution, and manual input transfers. It uses no GitHub or Supabase
service. The current public demo remains available separately.

Install R, Make and Docker, then prepare the five host R packages once while online:

```sh
Rscript --vanilla scripts/setup-host.R --local
```

After unpacking the saved source ZIP and pulling or loading its image (see
[Repeat the archived calculation](#repeat-the-archived-calculation)), start:

```sh
sh scripts/local.sh --port 8765 --workspace /absolute/local-runs
```

Open `http://127.0.0.1:8765`. Change settings and run jobs from the same diagram.
The workspace holds new results; the archived source and reference results stay
available for comparison. Stop the local service with Ctrl+C. Linux or a POSIX
environment such as WSL is required; the supplied images use Linux AMD64.
The prepared package and images can be kept on local storage and shared together
through a research archive. Starting this local runner requires no internet access.

## Prepare an offline share

With a completed release ZIP, its recorded images available in Docker and a cache
of the installed host packages' source archives, run:

```sh
make portable ARCHIVE=/path/to/release.zip OUTPUT=/path/to/new-share PACKAGE_SOURCES=/path/to/R-sources
```

The source cache must contain the exact installed versions and their dependencies
as `package_version.tar.gz`. Preparation checks these identities, preserves the
images and writes checksums. It retrieves nothing from CRAN, GitHub or a registry.
Choose a new output directory; its `workflow/` retains the release and manifest,
with image archives and host package sources alongside it.

On another computer with R development headers, Make, Docker and a suitable C/C++
compiler, use the prepared directory without online services:

```sh
Rscript offline-host-install.R --library /absolute/offline-R-library
R_LIBS_USER=/absolute/offline-R-library Rscript workflow/scripts/offline.R archive-load runtime-copy
R_LIBS_USER=/absolute/offline-R-library make -C workflow local
```

Use `make -C workflow reproduce` with the same `R_LIBS_USER` to compare the archived
calculation. Keep the directory's source, reference results, receipts and checksums
together when copying it to independent storage or a research archive. New local
results retain their own producing records in a separate workspace.

## Repeat the archived calculation

Unpack the offline ZIP and open `START-HERE.html`. Its table links each result
to the PDF, numerical output, producing record and R source. `code.html` lists
the preserved coordinator and component sources. Reading uses local files.

The ZIP preserves source, inputs, settings, reference outputs and runtime
identities. Docker image bytes are separate: keep the ZIP and an archive of
every image in `runtime-catalogue.json` on independent storage.

Use R with `jsonlite`, `digest`, `DBI` and `RSQLite`, Make, Docker and a POSIX
shell (Linux, macOS or Windows with WSL). The supplied images use Linux AMD64;
ARM hosts require compatible Docker emulation.

If you have no saved image copy, pull the image named in
`runtime-catalogue.json` once while online. For the current saved example this is:

```sh
docker pull ghcr.io/pacificcommunity/fisheries-workflow@sha256:95bed2c974a17ab026f63f973da2a71ecd18e3a79aa90a84e7b32dc6888b6e30
```

If you saved the image earlier, load it instead:

```sh
sh scripts/preserve-runtime.sh load /absolute/runtime-copy
```

Then, from the extracted folder:

```sh
make reproduce
```

The loader checks archive checksums before loading, then verifies every restored
image's config ID, platform and ordered software layers. Reproduction verifies
the packaged file manifest, uses the preserved source snapshots and recorded
settings, disables image pulls and container networking, and compares new
numerical outputs with `reference/`. Results go to `offline-runs/`.
A restored image need not retain its registry digest label: its exact config and
layers must still match the preserved catalogue.

A single-job download repeats its declared job by default. To select a saved job
explicitly, or compare an existing reproduction:

```sh
make reproduce JOB=cpue_a
Rscript --vanilla scripts/offline.R compare cpue_a
```

Its required inputs are checked or prepared; unrelated saved results retain
their producing records. Set `PAPER_OFFLINE_OUTPUT=/absolute/results` to choose
a separate result folder. Keep `reference/` unchanged.

`comparison-policy.json` declares relative tolerance `1e-8` and absolute tolerance
`1e-9`. Assessment log residuals permit absolute `1e-8` after consistency checks;
near-zero gradients have magnitude and difference caps of `1e-7` conditional on
matching successful fit diagnostics. Copied assessment fields must equal their
own source output. JSON structure and nonnumerical values must match. These are
reproduction comparison rules, not model-accuracy guarantees.

If all recorded images are available locally, preserve them before archiving:

```sh
sh scripts/preserve-runtime.sh save /absolute/runtime-copy
sh scripts/preserve-runtime.sh verify /absolute/runtime-copy
```

This writes one `runtime-images/<config>.tar` per distinct image, archive
checksums and a catalogue receipt. Mixed images used by retained jobs are
included. Save, verify and load never pull software or retrieve source.

For development, work in a separate source checkout and follow [ADAPT.md](ADAPT.md).
The preservation runner rejects changes to packaged files. Historical releases
keep their original execution tools and instructions.

## Running on a batch cluster

Some clusters start each batch job inside a container, for example HTCondor's
docker universe. The coordinator then cannot start containers of its own. Run it
inside the pinned image instead and select the process runtime: each job's Make
target runs as a child process with the same command, contract variables
(`JOB`, `CONTEXT`, `OUT`, `REPORT_DIR`, `PAPER_RUNTIME_IMAGE`,
`PAPER_RUNTIME_IMAGE_URL`, `OMP_NUM_THREADS=1`, `OPENBLAS_NUM_THREADS=1`),
folders and time limit as in its container. Thread counts are never taken from
the coordinator, which a scheduler may set to the slot's cores.

The selection is explicit. `PAPER_RUNTIME=process` (or `--runtime process`)
chooses it; without it the coordinator uses Docker. `PAPER_RUNTIME_DECLARED_IMAGE`
must name the image digest the batch job runs in, and it must equal the image
each job requires. If HTCondor's job ad names a different image (or one that is
not a Docker image), the run stops.

The image holds R, Quarto and the analysis packages. The coordinator also needs
DBI and RSQLite, which the image lacks: install them into a writable library.
An example submit file, using the extracted offline ZIP:

```
universe                = docker
docker_image            = ghcr.io/pacificcommunity/fisheries-workflow@sha256:95bed2c974a17ab026f63f973da2a71ecd18e3a79aa90a84e7b32dc6888b6e30
executable              = run-on-cluster.sh
transfer_input_files    = fisheries-workflow-offline.zip
should_transfer_files   = YES
when_to_transfer_output = ON_EXIT
transfer_output_files   = offline-runs.tar.gz
environment             = "PAPER_RUNTIME=process PAPER_RUNTIME_DECLARED_IMAGE=ghcr.io/pacificcommunity/fisheries-workflow@sha256:95bed2c974a17ab026f63f973da2a71ecd18e3a79aa90a84e7b32dc6888b6e30"
request_cpus            = 2
request_memory          = 8GB
request_disk            = 10GB
output                  = job.out
error                   = job.err
log                     = job.log
queue
```

with `run-on-cluster.sh`:

```sh
#!/bin/sh
set -e
unzip -q fisheries-workflow-offline.zip -d workflow
[ -d hostlib/RSQLite ] || Rscript --vanilla -e 'options(HTTPUserAgent = sprintf("R/%s R (%s)", getRversion(), paste(getRversion(), R.version["platform"], R.version["arch"], R.version["os"])))' \
  -e 'dir.create("hostlib"); install.packages(c("DBI", "RSQLite"), lib = "hostlib", repos = Sys.getenv("CRAN"))'
export R_LIBS_USER="$PWD/hostlib" PAPER_OFFLINE_OUTPUT="$PWD/offline-runs"
status=0
make -C workflow reproduce || status=$?
tar czf offline-runs.tar.gz offline-runs
exit $status
```

`CRAN` is set in the image to a dated package snapshot. If batch jobs cannot
reach it, install the two packages once into `hostlib/` inside the same image on
a computer that can, and transfer that folder with the job. From a source checkout
with hydrated sources, the equivalent run is
`Rscript --vanilla scripts/run-workflow.R run --runtime process --output runs`.

What the process runtime does not isolate:

- All jobs share the batch job's container, user, network and temporary disk.
  Each target gets private home, temporary and XDG folders, but no container
  boundary.
- The environment differs from a container's. Besides the contract variables, a
  target receives only `PATH`, `LANG`, `LC_ALL`, `TZ`, `R_HOME` and `R_VERSION`
  from the coordinator. Other variables the image sets
  (for this image `CRAN`, `MAKEFLAGS`, `PYTHONDONTWRITEBYTECODE` and
  `PYTHONUNBUFFERED`) are not passed, and `PAPER_RUNTIME_IMAGE_ID` is unset.
- There are no per-job CPU or memory limits; the batch job's request bounds them
  together. Each target runs with one OpenMP and one OpenBLAS thread and its
  time limit.
- The source is not mounted read-only. Before and after every target, every
  component checkout must hold exactly its pinned files and bytes; an added,
  changed or missing file stops this and every later target.
- The coordinator cannot verify image bytes from inside the image. Records name
  the declared image with `image_verification: declared-not-verified` and
  `execution: process`, without an image config ID or layers. The scheduler's
  digest pin is what selects the image. Such a run cannot be packaged as an
  offline release, because the release format requires image config and layers.

Numerical outputs are compared with the saved results by the same rules as any
reproduction (`make reproduce`, or `scripts/offline.R compare`).

## Cite a version

Cite the version you used. `CITATION.cff` gives its title, version and release
date, and [NEWS.md](NEWS.md) lists the changes in each version.
