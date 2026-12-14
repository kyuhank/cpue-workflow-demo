# Jobs and how they connect

The coordinator runs 22 jobs held in three analysis repositories. Each
repository has its own Makefile, R code and image settings. The
[job list](../workflow/jobs.json) gives each job's parents and stage; the
browser shows the same graph.

| Job | Uses output from |
| --- | --- |
| [Submission](submission/README.md) | the supplied source records |
| [Quality check](qc/README.md) | submission |
| [Prepare and load](database/README.md) | quality check; the accepted submission is stored in SQLite |
| [Extract](extract/README.md) | database |
| [CPUE A](cpue_a/README.md), [CPUE B](cpue_b/README.md) | extract |
| [CPUE summary](cpue_summary/README.md) → [report](cpue_report/README.md) | CPUE A and B |
| [Prepare A](prepare_a/README.md), [Prepare B](prepare_b/README.md) | extract and the matching CPUE index |
| [Assessment A1](assessment_a1/README.md), [A2](assessment_a2/README.md) | prepare A |
| [Assessment B1](assessment_b1/README.md), [B2](assessment_b2/README.md) | prepare B |
| [Assessment summary](assessment_summary/README.md) → [report](assessment_report/README.md) | all four assessment cases |
| [MSE preparation](mse_prepare/README.md) | all four assessment cases |
| [Constant](mse_constant/README.md), [index](mse_index/README.md) and [buffered](mse_buffered/README.md) rules | MSE preparation |
| [MSE summary](mse_summary/README.md) → [report](mse_report/README.md) | all three rules |

## Run one job

From the coordinator checkout:

```sh
make job JOB=cpue_a
```

This prepares any missing or changed inputs, runs the pinned code and writes
`runs/cpue_a/output.json`, `report.pdf` and `record.json`. The record names the
jobs that produced each input, the settings, the source commit, the checksums
and the software used. `runs/state.json` holds the state of the whole workflow.
`OUTPUT=DIR` writes to another folder; `SETTINGS=FILE` gives settings as JSON.

## Where the code is

| Repository | Jobs | R library |
| --- | --- | --- |
| [CPUE](https://github.com/kyuhank/fisheries-workflow-cpue-demo) | submission to CPUE report (8) | `R/cpue.R` |
| [Assessment](https://github.com/kyuhank/fisheries-workflow-assessment-demo) | preparation to assessment report (8) | `R/assessment.R` |
| [MSE](https://github.com/kyuhank/fisheries-workflow-mse-demo) | preparation to MSE report (6) | `R/mse.R` |

Each repository's README shows how to run its Makefile with a given context. A
job's `jobs/<job>/run.R` defines `calculate(context)`, and the repository's R
adapter loads the helpers and libraries it declares, so a copied `run.R` does not
run on its own. The MSE repository keeps its own copy of the assessment
recurrence it needs.

## What the analyses do

CPUE gives a relative annual index. Assessment preparation joins it with annual
catch in tonnes for consecutive years. The four fixed-growth assessment cases
each report convergence, gradient, boundary, biomass and balance checks; the
differences between cases are not confidence intervals. The MSE compares
harvest rules with the same seeded errors and simple assumptions; it gives no
calibrated measure of stock risk.

Source fields, masked cells and units are described in the
[data guide](../data/public/README.md). See [ADAPT.md](../ADAPT.md) for changing
sources and software, and [OFFLINE.md](../OFFLINE.md) for rerunning a saved run.
