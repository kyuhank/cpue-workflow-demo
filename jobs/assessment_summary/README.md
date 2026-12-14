# Compare assessments (`assessment_summary`)

Compare the four fixed-growth Schaefer sensitivity cases, their biomass trajectories and fit diagnostics.

**Steps:** Four fitted cases → compare trajectories → sensitivity summary.

**Inputs:** The fitted `series`, r, K, convergence and bounds in all four assessment outputs.

**Runs after:** [Assessment A1 (`assessment_a1`)](../assessment_a1/README.md), [Assessment A2 (`assessment_a2`)](../assessment_a2/README.md), [Assessment B1 (`assessment_b1`)](../assessment_b1/README.md), [Assessment B2 (`assessment_b2`)](../assessment_b2/README.md).

**Settings:** none.

Biomass is given as B/K and catch in tonnes. Growth and starting depletion are fixed assumptions for sensitivity; a converged fit says nothing about the real stock or its uncertainty.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=assessment_summary
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/jobs/assessment_summary/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/assessment_summary/output.json` | result values |
| `runs/assessment_summary/report.pdf` | report (Quarto PDF) |
| `runs/assessment_summary/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/R/render.R) |
| `runs/assessment_summary/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Assessment report (`assessment_report`)](../assessment_report/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_summary/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_summary/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_summary/record.json)
