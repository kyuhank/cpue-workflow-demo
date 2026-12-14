# Assessment A2 (`assessment_a2`)

Fit a simple Schaefer model to index A with the selected fixed intrinsic growth and initial biomass equal to K. RTMB estimates one log(K) parameter; catchability q is profiled.

**Steps:** Annual index and catches → fixed-growth Schaefer fit → biomass trajectory.

**Inputs:** Joined index and catch `rows` in `runs/prepare_a/output.json`.

**Runs after:** [Prepare inputs A (`prepare_a`)](../prepare_a/README.md).

**Settings:** `growth_rate_2` saved as `r` (default: 0.30; choices: 0.25, 0.30, 0.35).

Biomass is given as B/K and catch in tonnes. Growth and starting depletion are fixed assumptions for sensitivity; a converged fit says nothing about the real stock or its uncertainty.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=assessment_a2
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/jobs/assessment_a2/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/assessment_a2/output.json` | result values |
| `runs/assessment_a2/report.pdf` | report (Quarto PDF) |
| `runs/assessment_a2/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/R/render.R) |
| `runs/assessment_a2/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Compare assessments (`assessment_summary`)](../assessment_summary/README.md), [Prepare MSE (`mse_prepare`)](../mse_prepare/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_a2/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_a2/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/assessment_a2/record.json)
