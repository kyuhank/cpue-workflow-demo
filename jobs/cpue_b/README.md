# CPUE analysis B (`cpue_b`)

Estimate the alternative annual CPUE index with a year-and-quarter quasipoisson GLM and an assumed effort creep (1% a year by default).

**Steps:** Catch and effort rows → effective effort (assumed creep) → year-and-quarter GLM → annual CPUE index B.

**Inputs:** The aggregate `sets` rows in `runs/extract/output.json`.

**Runs after:** [Extract (`extract`)](../extract/README.md).

**Settings:** `effort_creep_b`, recorded as `effort_creep` (default: 0.01 per year; choices 0, 0.005, 0.01, 0.02).

Reported hooks in year y are multiplied by (1 + c)^(y − first year) before fitting, where c is the creep rate; at the default c = 0.01, index B falls about 1% a year faster than it would without creep. The offset (on effective hooks), prediction strata and first-year scaling are the same as for A, but the model has quarter effects instead of cell–quarter effects. On these data, quarter effects partly mix in differences between areas. The output gives nominal fish per 1,000 reported hooks and standardised fish per 1,000 effective hooks. The synthetic test data keep the earlier year-only Poisson example.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=cpue_b
```

The code is in [run.R](https://github.com/kyuhank/cpue-workflow-cpue/blob/f53975a32435635583c6a9108e9d85502451be6f/jobs/cpue_b/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/cpue_b/output.json` | annual indices, absolute CPUE, prediction support and model checks |
| `runs/cpue_b/report.pdf` | report (Quarto PDF) |
| `runs/cpue_b/report.html` | result page, made by the [renderer](https://github.com/kyuhank/cpue-workflow-cpue/blob/f53975a32435635583c6a9108e9d85502451be6f/R/render.R) |
| `runs/cpue_b/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Compare CPUE results (`cpue_summary`)](../cpue_summary/README.md), [Prepare inputs B (`prepare_b`)](../prepare_b/README.md).

[Saved report (PDF)](https://kyuhank.github.io/cpue-workflow-demo/example/cpue_b/report.pdf) · [HTML](https://kyuhank.github.io/cpue-workflow-demo/example/cpue_b/report.html) · [Run record](https://kyuhank.github.io/cpue-workflow-demo/example/cpue_b/record.json)
