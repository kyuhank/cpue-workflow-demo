# Adapt the workflow

This page lists what to change to use the workflow for other jobs, software or
data.

## Where things are

| To change | Edit |
| --- | --- |
| Jobs, their inputs, stages and handovers | `workflow/jobs.json` |
| The job graph shown in the browser | `app/diagram.json` |
| Scheduling, saved records and bundles | `R/workflow.R` |
| Source pins and their checks | `R/sources.R`, `source-lock.template.json` |
| Input mapping, the SQLite database and what each job receives | `R/inputs.R`, `workflow/extract-public.sql` |
| Job software and how containers start | component `runtime.json`, `R/runtime.R` |
| The calculations | component `jobs/<job>/run.R`, `R/cpue.R`, `R/assessment.R`, `R/mse.R` |
| Result pages and reports | component `R/render.R`, `reports/results.qmd`, `jobs/*_report/report.qmd` |
| Browser pages built from finished outputs | `scripts/build-site.R`, `app/` |

## Change an analysis

The calculations live in three repositories:
[CPUE](https://github.com/kyuhank/cpue-workflow-cpue),
[assessment](https://github.com/kyuhank/cpue-workflow-assessment) and
[MSE](https://github.com/kyuhank/cpue-workflow-mse). The source lock
names the exact commit of each, and `make hydrate-sources` checks them and
copies them into `components/`.

To change an analysis, edit it in its own checkout, test it and commit it. Then
update its pin in the coordinator and run `python3 scripts/pin-guide-links.py`,
so the job guides link to the same commits (`make check` fails until they do).

Each analysis repository can also run on its own:

```sh
make -C /path/to/analysis runtime JOB=cpue_a
make -C /path/to/analysis run JOB=cpue_a CONTEXT=/absolute/context.json OUT=/absolute/result
```

Use a job that belongs to that repository. `CONTEXT` holds the parent values and
settings the job needs; each repository's README has an example. The Makefile
finds the job's image, mounts the source read-only and runs the job. The
coordinator calls the same repository's `inside-job`, `info` and `render`
targets. Rendering uses the saved values and does not refit.

## Change the software

Each analysis repository's `runtime.json` names the image by digest, with its
platform and package link. Its `default` applies to every job in that
repository; `jobs` can set a different image for one job. The coordinator's
`runtime-overrides.json` can also set the image for a job.

Only the image a job actually uses counts towards that job's signature, so
changing it reruns that job and the jobs after it. Editing a shared helper or
recipe reruns every job that uses it. Run records name the image, its layers and
the software versions used for calculation and for rendering.

## Add a job

1. Declare its parents and stage in `workflow/jobs.json`.
2. Register its repository in `R/sources.R`.
3. In that repository, add `jobs/<job>/run.R`, which defines `calculate(context)`
   and returns a named list, plus any libraries it needs and a README.
4. Add the same node and edges to `app/diagram.json`; the site build checks that
   it matches the job graph.
5. Declare its settings in `workflow_job_settings()` and its inputs and units in
   `R/inputs.R`, then test the new branch of the graph.

## Use other data

For another fishery, check the source fields, units, missing or suppressed
cells, the SQL selection and what the CPUE model can predict. Annual catch in
tonnes is kept apart from the fleet CPUE data. Keep the source releases and
their notices. Then review the fixed-growth assessment assumptions, its
diagnostics and the seeded MSE scenarios. The example gives no validated stock
advice.

## Build and package

`make run OUTPUT=runs` calculates and renders the results. `make site
OUTPUT=runs` builds the pages from those finished files and refuses sources or
files that do not match their records. `scripts/release.R` packages a release
with its exact sources, reference records, comparison rules and list of images.
Keep the image archives with the download, as described in
[OFFLINE.md](OFFLINE.md). Earlier release archives keep their own sources and
instructions.
