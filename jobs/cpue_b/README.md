# CPUE analysis B (`cpue_b`)

Estimate the alternative annual CPUE index with a year-and-quarter quasipoisson GLM and an assumed effort creep of 1% a year.

**Path:** Catch and effort rows → effective effort (1% a year creep) → year-and-quarter GLM → annual CPUE index B.

**Inputs:** The aggregate `sets` rows in `runs/extract/output.json`.

**From:** [Extract data (`extract`)](../extract/README.md).

**Settings:** Effort creep fixed at 0.01 per year (`{"effort_creep": 0.01}`).

Reported hooks in year y are multiplied by 1.01^(y − first year) before fitting, so B falls about 1% a year faster than an index without creep. Use the same log(hooks / 1000) offset (on effective hooks), prediction support and first-year normalisation as A, with quarter effects instead of cell–quarter effects. Quarter effects partly confound spatial differences on this support. Saved output includes nominal fish per 1,000 reported hooks and standardised fish per 1,000 effective hooks. Synthetic fixtures retain the year-only Poisson example.

From the repository root, run this job and prepare any required inputs:

```sh
make job JOB=cpue_b
```

[run.R](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/8fede2f8dae12bc4c2f27c91df4d4bdfe947c16b/jobs/cpue_b/run.R) is the entry point. It receives the coordinator’s named
`context` and uses the recorded shared libraries; a copied script is not standalone.
See the [job guide](../README.md) for container and output options.

| Saved file | Contents |
| --- | --- |
| `runs/cpue_b/output.json` | annual indices, absolute CPUE, prediction support and model checks |
| `runs/cpue_b/report.pdf` | compiled Quarto result PDF |
| `runs/cpue_b/report.html` | result page from [component renderer](https://github.com/kyuhank/fisheries-workflow-cpue-demo/blob/8fede2f8dae12bc4c2f27c91df4d4bdfe947c16b/R/render.R) |
| `runs/cpue_b/record.json` | producing inputs, settings, exact code and software |

**Used by:** [Compare CPUE results (`cpue_summary`)](../cpue_summary/README.md), [Prepare inputs B (`prepare_b`)](../prepare_b/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_b/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_b/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/cpue_b/record.json)
