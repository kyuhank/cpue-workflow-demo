#!/usr/bin/env Rscript
# A full run must show the QC return loop: QC rejects the zero-hooks record, the
# submission goes back to the provider, the corrected rows are resubmitted, QC
# passes, and only then is the database loaded. Later values must not change.
script <- sub("^--file=", "", commandArgs()[startsWith(commandArgs(), "--file=")][[1L]])
repo <- normalizePath(file.path(dirname(script), ".."), mustWork = TRUE)
source(file.path(repo, "R/sources.R"))
source(file.path(repo, "R/inputs.R"))
source(file.path(repo, "R/workflow.R"))
workflow_require()
fixture <- tempfile("qc-return-test-")
dir.create(fixture)
Sys.setenv(PAPER_DATA_MODE = "synthetic")
options(workflow.root = fixture)
copy_file <- function(from, to) {
  dir.create(dirname(to), recursive = TRUE, showWarnings = FALSE)
  if (!file.copy(from, to, overwrite = TRUE)) stop("Cannot create test fixture")
}
for (name in c("R/sources.R", "R/inputs.R", "R/workflow.R", "R/runtime.R", "workflow/jobs.json", "workflow/extract.sql", "workflow/extract-public.sql", "workflow/extract-catch.sql")) {
  copy_file(file.path(repo, name), file.path(fixture, name))
}
# Aggregate rows in the public layout (stratum, cell, quarter); no zero effort is supplied.
rows <- list()
for (year in 2021:2023) {
  for (quarter in 1:2) {
    rows[[length(rows) + 1L]] <- list(
      set_id = sprintf("r%d_%d", year, quarter), source_row = length(rows) + 1L,
      year = year, vessel = "FJ", fleet = "FJ", quarter = quarter, cell = "15S175E", stratum = paste0("15S175E_Q", quarter), hooks = 5000 + 100 * length(rows), catch_n = 40L + length(rows)
    )
  }
}
catches <- lapply(2021:2023, function(year) list(year = year, catch_t = 1000 + year - 2021))
json_write(list(sets = rows, catch = catches), file.path(fixture, "data/frozen-source.json"))
lock <- json_read(file.path(repo, "source-lock.template.json"))
origins <- list()
files <- c("Makefile", "runtime.json", "SOURCE.json", "R/common.R", "R/adapter.R", "R/runtime.R", "R/render.R", "scripts/run-job.R", "scripts/render.R", "reports/results.qmd")
for (group in names(source_groups)) {
  spec <- lock$repositories[[group]]
  target <- file.path(fixture, "components", group)
  lock$repositories[[group]]$checkout <- paste0("components/", group)
  for (name in c(files, paste0("R/", group, ".R"), paste0("jobs/", source_groups[[group]], "/run.R"), paste0("jobs/", tail(source_groups[[group]], 1L), "/report.qmd"))) {
    path <- file.path(target, name)
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    if (name == "runtime.json") {
      json_write(list(schema_version = 1L, default = list(image = paste0("example/test@sha256:", strrep("1", 64L)), platform = "linux/amd64", package_url = ""), jobs = json_object()), path)
    } else {
      writeLines(paste("# Test fixture", name), path)
    }
    origins[[paste0("components/", group, "/", name)]] <- list(repository = spec$repository, commit = spec$commit, path = name, sha256 = file_sha256(path))
  }
}
lock$snapshot_manifest <- "source-origins.json"
json_write(list(schema_version = 1L, jobs = json_object()), file.path(fixture, "runtime-overrides.json"))
json_write(lock, file.path(fixture, "source-lock.json"))
json_write(list(schema_version = 1L, sources = origins), file.path(fixture, "source-origins.json"))

# Use the pinned submission and QC code when the analysis sources are assembled.
component <- file.path(repo, "components/cpue")
pinned <- all(file.exists(file.path(component, c("R/common.R", "jobs/submission/run.R", "jobs/qc/run.R"))))
component_job <- function(key, context) {
  environment <- new.env(parent = globalenv())
  if (pinned) {
    sys.source(file.path(component, "R/common.R"), envir = environment)
    sys.source(file.path(component, "jobs", key, "run.R"), envir = environment)
    result <- environment$calculate(context)
  } else {
    # Same rules as the pinned jobs: pass submitted rows; QC replaces invalid ones.
    submitted <- list(
      sets = Filter(function(row) row$year <= context$settings$last_year, context$source$sets),
      catch = Filter(function(row) row$year <= context$settings$last_year, context$source$catch)
    )
    if (key == "submission") {
      return(submitted)
    }
    invalid <- Filter(function(row) row$hooks <= 0, context$parents$submission$sets)
    result <- list(returned = lapply(invalid, function(row) row$set_id), rows = length(submitted$sets))
    if (length(invalid)) attr(result, "workflow_effects") <- list(resubmit_submission = submitted)
  }
  result
}
backend <- list(
  prepare = function(job, sources, output) {
    descriptor <- list(
      image = paste0("example/test@sha256:", strrep("1", 64L)), image_id = paste0("sha256:", strrep("1", 64L)),
      platform = "linux/amd64", rootfs_diff_ids = list(paste0("sha256:", strrep("a", 64))), entrypoint = "make inside-job"
    )
    list(descriptor = descriptor, software = list(container = descriptor$image, image_id = descriptor$image_id, R = "test-double"))
  },
  calculate = function(job, context, folder, runtime) {
    key <- job$key
    effects <- json_object()
    annual <- lapply(2021:2023, function(year) list(year = year, index = 1, catch_t = 1000, observed_index = 1))
    result <- if (key %in% c("submission", "qc")) component_job(key, context) else if (key == "extract") context$extracted else if (key %in% c("cpue_a", "cpue_b")) list(series = annual) else if (startsWith(key, "assessment_") && !key %in% c("assessment_summary", "assessment_report")) list(K = 10000, r = 0.25, q = 0.01, next_biomass_t = 5000, series = annual) else list(job = key)
    if (!is.null(attr(result, "workflow_effects"))) {
      effects <- attr(result, "workflow_effects")
      attr(result, "workflow_effects") <- NULL
    }
    list(result = result, effects = effects)
  },
  render = function(job, result, record, folder, runtime, sources) {
    writeLines("<html>Runtime-double artifact</html>", file.path(folder, "report.html"))
    writeLines("%PDF-1.7 runtime-double artifact", file.path(folder, "report.pdf"))
    writeLines("Test-double report", file.path(folder, "report.qmd"))
    json_write(list(result = result), file.path(folder, "report-data.json"))
    list(
      quarto_executed = TRUE, runtime = runtime$descriptor, software = runtime$software,
      artifacts = as.list(c("report.html", "report.pdf", "report.qmd", "report-data.json")), test_double = TRUE
    )
  }
)
output <- file.path(fixture, "runs")
workflow <- new_workflow(output, runtime_backend = backend, handover = NULL, execution = list(max_workers = 2L))
run <- workflow_run(workflow)
stopifnot(length(run$run) == 22L, length(workflow$records) == 22L)

# 1. Event order for the data jobs.
events <- Filter(function(event) event$state != "activity" && event$job %in% c("submission", "qc", "database"), workflow$events)
sequence <- vapply(events, function(event) paste(event$job, event$state), character(1))
expected <- c(
  "submission running", "submission complete", "qc running", "qc failed", "submission returned",
  "submission running", "submission complete", "qc running", "qc complete", "database running", "database complete"
)
if (!identical(sequence, expected)) stop("QC return order differs:\n", paste(sequence, collapse = "\n"))
resubmit <- Filter(function(event) identical(event$activity, "resubmit"), workflow$events)
stopifnot(length(resubmit) == 1L, identical(resubmit[[1L]]$job, "submission"))
failed <- Filter(function(event) event$job == "qc" && event$state == "failed", workflow$events)[[1L]]
stopifnot(grepl("Zero effort", failed$message))

# 2. QC names the returned record; the corrected submission equals the supplied rows.
qc <- json_read(file.path(output, "qc/output.json"))
stopifnot(identical(unlist(qc$returned), rows[[1L]]$set_id))
submitted <- json_read(file.path(output, "submission/output.json"))
stopifnot(all(vapply(submitted$sets, function(row) row$hooks > 0, logical(1))))
stopifnot(identical(
  json_encode(lapply(submitted$sets, function(row) row[c("set_id", "hooks", "catch_n")])),
  json_encode(lapply(rows, function(row) row[c("set_id", "hooks", "catch_n")]))
))
stopifnot(identical(workflow$records$qc$inputs$submission$checksum, workflow$records$submission$outputs[["output.json"]]))
snapshot <- DBI::dbConnect(RSQLite::SQLite(), dbname = file.path(output, "database/snapshot.sqlite"), flags = RSQLite::SQLITE_RO)
loaded <- DBI::dbGetQuery(snapshot, "SELECT COUNT(*) AS n, MIN(hooks) AS low FROM sets")
DBI::dbDisconnect(snapshot)
stopifnot(loaded$n == length(rows), loaded$low > 0)
# The returned submission's earlier container receipt cannot certify the corrected rows.
stopifnot(is.null(workflow$records$submission$execution$calculation))

# 3. Records stay valid; a later setting change does not repeat the data jobs.
stopifnot(all(vapply(names(workflow$records), function(key) workflow_valid(workflow, key), logical(1))))
workflow_configure(workflow, list(growth_rate_2 = 0.35))
plan <- workflow_plan(workflow, "assessment_a2")
stopifnot(!any(c("submission", "qc", "database") %in% unlist(plan$run)))
cat("QC return loop checks passed", if (pinned) "with the pinned submission and QC code." else "with equivalent doubles (sources not assembled).", "\n")
unlink(fixture, recursive = TRUE)
