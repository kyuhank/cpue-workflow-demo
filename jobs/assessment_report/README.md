# Assessment report (`assessment_report`)

Write the saved assessment comparison up as a Quarto report. It describes the fixed assumptions, convergence and bounds; it does not refit and gives no confidence intervals.

**Steps:** Saved assessment comparison → describe cases and checks → assessment report.

**Inputs:** `runs/assessment_summary/output.json` and the report job's saved run record.

**Runs after:** [Compare assessments (`assessment_summary`)](../assessment_summary/README.md).

**Settings:** none.

Biomass is given as B/K and catch in tonnes. Growth and starting depletion are fixed assumptions for sensitivity; a converged fit says nothing about the real stock or its uncertainty.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=assessment_report
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/jobs/assessment_report/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/assessment_report/output.json` | result values |
| `runs/assessment_report/report.pdf` | report (Quarto PDF) |
| `runs/assessment_report/report.html` | result page, made from [report.qmd](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/jobs/assessment_report/report.qmd) |
| `runs/assessment_report/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** no other job.

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_report/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_report/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_report/record.json)
