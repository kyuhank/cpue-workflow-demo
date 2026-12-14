# Prepare inputs B (`prepare_b`)

Join CPUE index B to annual catches by year and reject an index year without a matching catch.

**Steps:** Index B and annual catches → join by year → assessment inputs B.

**Inputs:** The index `series` in `runs/cpue_b/output.json` and annual `catch` in `runs/extract/output.json`.

**Runs after:** [Extract data (`extract`)](../extract/README.md), [CPUE analysis B (`cpue_b`)](../cpue_b/README.md).

**Settings:** none.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=prepare_b
```

The code is in [run.R](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/jobs/prepare_b/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/prepare_b/output.json` | result values |
| `runs/prepare_b/report.pdf` | report (Quarto PDF) |
| `runs/prepare_b/report.html` | result page, made by the [renderer](https://github.com/kyuhank/fisheries-workflow-assessment-demo/blob/7d532c7c4327a8bc601ad36cd6f812540bf57d7f/R/render.R) |
| `runs/prepare_b/record.json` | run record: inputs and the jobs that made them, settings, code and software |

**Used by:** [Assessment B1 (`assessment_b1`)](../assessment_b1/README.md), [Assessment B2 (`assessment_b2`)](../assessment_b2/README.md).

[Saved report (PDF)](https://kyuhank.github.io/fisheries-workflow-demo/example/prepare_b/report.pdf) · [HTML](https://kyuhank.github.io/fisheries-workflow-demo/example/prepare_b/report.html) · [Run record](https://kyuhank.github.io/fisheries-workflow-demo/example/prepare_b/record.json)
