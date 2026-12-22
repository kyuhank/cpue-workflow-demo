# Database (`database`)

Check the accepted records and summarise what the snapshot covers. The coordinator stores the same records in the SQLite snapshot.

**Steps:** Accepted rows → save SQLite snapshot → fixed data inputs.

**Inputs:** The accepted rows in `runs/submission/output.json`. The job waits for the quality check and records it as its parent.

**Runs after:** [Quality check (`qc`)](../qc/README.md).

**Settings:** none.

To run this job, and any jobs it needs, from the repository root:

```sh
make job JOB=database
```

The code is in [run.R](https://github.com/kyuhank/cpue-workflow-cpue/blob/f53975a32435635583c6a9108e9d85502451be6f/jobs/database/run.R). It takes the `context` passed by the coordinator and uses
the repository's shared libraries, so a copied `run.R` does not run on its own.
See the [job guide](../README.md) for output options.

| Saved file | Contents |
| --- | --- |
| `runs/database/output.json` | result values |
| `runs/database/report.pdf` | report (Quarto PDF) |
| `runs/database/report.html` | result page, made by the [renderer](https://github.com/kyuhank/cpue-workflow-cpue/blob/f53975a32435635583c6a9108e9d85502451be6f/R/render.R) |
| `runs/database/record.json` | run record: inputs and the jobs that made them, settings, code and software |
| `runs/database/snapshot.sqlite` | accepted fixed database snapshot |

**Used by:** [Extract (`extract`)](../extract/README.md).

[Saved report (PDF)](https://kyuhank.github.io/cpue-workflow-demo/example/database/report.pdf) · [HTML](https://kyuhank.github.io/cpue-workflow-demo/example/database/report.html) · [Run record](https://kyuhank.github.io/cpue-workflow-demo/example/database/record.json)
