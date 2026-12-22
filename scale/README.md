# Scale test

Runs the workflow at every combination of its supplied settings, 144 grid points
of 22 jobs each, and checks that tracing, selective rerun and the record check
hold across all of them.

| File | Purpose |
| --- | --- |
| `grid.py` | writes `grid.json`: settings, the one change made at each point, and the point that change leads to |
| `run-lanes.sh` | runs the points of one batch job in two lanes side by side |
| `run-points.sh` | runs points inside the pinned image (process mode, one worker): full run, the change rerun from the last job, record check, tamper test |
| `check_records.py` | the standalone record check: every output against its run record, every input against its producer |
| `tamper.py` | flips one byte of one recorded output and checks that the record check names that file |
| `summarise.py` | keeps checksums, settings and times of one output folder |
| `check-grid.py` | checks the collected results against the grid and `workflow/jobs.json` |

What `check-grid.py` requires:

- every point ran; each folder has the 22 records, the same records as `state.json`,
  and the settings of its grid point in the workflow and in each job record;
- the record check finds nothing on every folder, and names the tampered file;
- after a change, the jobs that rerun are the jobs that record the changed setting
  and everything downstream of them (from `workflow/jobs.json`), as planned and as
  observed; kept jobs are unchanged;
- every output after the change equals a fresh run of the neighbouring grid point;
- each job has as many distinct outputs as distinct combinations of the settings
  upstream of it.

Coordinator time per job (`coordinator_seconds_per_job_upper_bound`) is the
workflow's wall time minus the times in the jobs' process receipts, divided by
22. It is an upper bound: it also holds the coordinator's start, image and
software probes, and the first submission run before the QC return.

The 144 points are separate workflows, not one graph of 3,168 jobs: the planner
and the state file stay at 22 jobs per workflow.
