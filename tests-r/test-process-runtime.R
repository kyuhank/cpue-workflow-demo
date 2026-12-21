#!/usr/bin/env Rscript
# The process runtime: explicit selection, declared-image checks and the same Make
# contract as a container. Runs a small fixture component; no Docker execution.
script <- sub("^--file=", "", commandArgs()[startsWith(commandArgs(), "--file=")][[1L]])
root <- normalizePath(file.path(dirname(script), ".."), mustWork = TRUE)
source(file.path(root, "R/sources.R"))
source(file.path(root, "R/runtime.R"))
source(file.path(root, "scripts/offline.R"))
workflow_require(c("jsonlite", "digest"))

failure <- function(expression, pattern) {
  error <- tryCatch({
    force(expression)
    NULL
  }, error = identity)
  if (!inherits(error, "error") || !grepl(pattern, conditionMessage(error), fixed = TRUE)) {
    stop("Expected an error containing '", pattern, "', got: ", if (inherits(error, "error")) conditionMessage(error) else "no error")
  }
}
image <- function(letter) paste0("example/runtime@sha256:", strrep(letter, 64L))
declared <- image("a")
entry <- list(image = declared, platform = "linux/amd64", package_url = "https://example.org/runtime")

fixture <- tempfile("process-runtime-")
dir.create(fixture)
marker <- file.path(fixture, "dockerenv")
writeLines("", marker)
options(workflow.container_markers = marker)
saved_env <- Sys.getenv(c("PAPER_RUNTIME", "PAPER_RUNTIME_DECLARED_IMAGE", "PAPER_OFFLINE", "_CONDOR_JOB_AD", "R_LIBS_USER"), unset = NA)
saved_job <- source_job
on.exit({
  for (name in names(saved_env)) if (is.na(saved_env[[name]])) Sys.unsetenv(name) else do.call(Sys.setenv, as.list(saved_env[name]))
  unlink(fixture, recursive = TRUE)
}, add = TRUE)
Sys.setenv(PAPER_OFFLINE = "0")
Sys.unsetenv(c("PAPER_RUNTIME", "PAPER_RUNTIME_DECLARED_IMAGE", "_CONDOR_JOB_AD"))

# One component whose targets report what they see.
component <- file.path(fixture, "cpue")
for (folder in c("R", "scripts")) dir.create(file.path(component, folder), recursive = TRUE)
writeLines(c(
  "JOB ?=", "CONTEXT ?=", "OUT ?=", "REPORT_DIR ?=", "export JOB CONTEXT OUT REPORT_DIR",
  "info:", "\t@Rscript --vanilla scripts/info.R",
  "inside-job:", "\t@Rscript --vanilla scripts/run-job.R",
  "render:", "\t@Rscript --vanilla scripts/render.R"
), file.path(component, "Makefile"))
writeLines('runtime_info_scope <- "component_environment"', file.path(component, "R/adapter.R"))
# The fixture scripts use base R only: the child sees no host library paths.
writeLines('cat(\'{"schema_version":1,"r":"\', as.character(getRversion()), \'","r_platform":"\', R.version$platform, \'","quarto":"fixture","scope":"component_environment","packages":{"base":"x"}}\', sep = "")', file.path(component, "scripts/info.R"))
writeLines(c(
  'context <- paste(readLines(Sys.getenv("CONTEXT"), warn = FALSE), collapse = "")',
  'if (grepl(\'"sleep":true\', context)) Sys.sleep(30)',
  'if (grepl(\'"write_source":true\', context)) writeLines("changed", "R/adapter.R")',
  'x <- as.numeric(sub(\'.*"x":([0-9.]+).*\', "\\\\1", context))',
  'seen <- c(Sys.getenv(c("JOB", "OMP_NUM_THREADS", "PAPER_RUNTIME_IMAGE", "PAPER_RUNTIME_IMAGE_URL", "R_LIBS_USER", "HOME", "OUT", "REPORT_DIR")), cwd = getwd(), tmp = tempdir())',
  'fields <- paste0(\'"\', names(seen), \'":"\', seen, \'"\', collapse = ",")',
  'writeLines(paste0(\'{"result":{"value":\', x * 2, \',"seen":{\', fields, \'}},"effects":{}}\'), file.path(Sys.getenv("OUT"), "response.json"))'
), file.path(component, "scripts/run-job.R"))
writeLines(c(
  'folder <- Sys.getenv("REPORT_DIR")',
  'writeLines("%PDF-1.7 fixture", file.path(folder, "report.pdf"))',
  'writeLines(\'{"quarto_executed":true,"version":"fixture","artifacts":["report.pdf"]}\', file.path(folder, "rendering.json"))'
), file.path(component, "scripts/render.R"))
json_write(list(schema_version = 1L, default = entry, jobs = json_object()), file.path(component, "runtime.json"))
json_write(list(jobs = source_groups$cpue), file.path(component, "SOURCE.json"))
sources <- new.env(parent = emptyenv())
sources$root <- fixture
sources$repositories <- list(cpue = list(root = component, repository = "https://example.org/cpue", commit = strrep("a", 40L)))
sources$files <- list(cpue = list("R/adapter.R" = file_sha256(file.path(component, "R/adapter.R"))))
source_job <- function(sources, key) c(list(group = source_group(key)), sources$repositories[[source_group(key)]])
reset <- function() rm(list = ls(.runtime_cache), envir = .runtime_cache)
prepare <- function(key = "cpue_a") {
  reset()
  runtime_prepare(list(key = key), sources, file.path(fixture, "runs"))
}

# Selection is explicit: unset means Docker, unknown names are refused.
stopifnot(identical(runtime_mode(), "docker"))
runtime_image <- function(...) stop("docker path selected")
failure(prepare(), "docker path selected")
Sys.setenv(PAPER_RUNTIME = "Process")
failure(runtime_mode(), "PAPER_RUNTIME must be docker or process")
Sys.setenv(PAPER_RUNTIME = "process")
stopifnot(identical(runtime_mode(), "process"))

# The declared image must be given, pinned, equal to the job's image and agree with the scheduler.
failure(prepare(), "requires PAPER_RUNTIME_DECLARED_IMAGE")
Sys.setenv(PAPER_RUNTIME_DECLARED_IMAGE = "example/runtime:latest")
failure(prepare(), "requires PAPER_RUNTIME_DECLARED_IMAGE")
Sys.setenv(PAPER_RUNTIME_DECLARED_IMAGE = image("b"))
failure(prepare(), "declares image")
Sys.setenv(PAPER_RUNTIME_DECLARED_IMAGE = declared)
options(workflow.container_markers = file.path(fixture, "absent"))
failure(prepare(), "must run inside the declared container image")
options(workflow.container_markers = marker)
ad <- file.path(fixture, ".job.ad")
writeLines(c('Cmd = "/bin/sh"', paste0('DockerImage = "', image("c"), '"')), ad)
Sys.setenv("_CONDOR_JOB_AD" = ad)
failure(prepare(), "scheduler records image")
writeLines(c('Cmd = "/bin/sh"', paste0('DockerImage = "', declared, '"')), ad)
stopifnot(!dir.exists(file.path(fixture, "runs", "cpue_a")))

# Calculation and rendering follow the container contract.
Sys.setenv(R_LIBS_USER = file.path(fixture, "host-library"))
runtime <- prepare()
stopifnot(
  identical(runtime$descriptor$execution, "process"), identical(runtime$descriptor$image, declared),
  identical(runtime$descriptor$image_verification, "declared-not-verified"),
  identical(runtime$descriptor$declared_by, "environment and scheduler job ad"),
  is.null(runtime$descriptor$image_id), is.null(runtime$descriptor$rootfs_diff_ids),
  identical(runtime$software$container, declared), identical(runtime$software$execution, "process"),
  identical(runtime$software$quarto, "fixture")
)
folder <- file.path(fixture, "runs", "cpue_a")
value <- runtime_calculate(list(key = "cpue_a"), list(key = "cpue_a", x = 21), folder, runtime)
seen <- value$result$seen
real_folder <- normalizePath(folder)
stopifnot(
  identical(value$result$value, 42L) || identical(value$result$value, 42),
  identical(seen$JOB, "cpue_a"), identical(seen$OMP_NUM_THREADS, "1"), identical(seen$PAPER_RUNTIME_IMAGE, declared),
  identical(seen$PAPER_RUNTIME_IMAGE_URL, entry$package_url), !grepl("host-library", seen$R_LIBS_USER, fixed = TRUE),
  identical(seen$OUT, real_folder), identical(seen$REPORT_DIR, real_folder),
  identical(normalizePath(seen$cwd), normalizePath(component)),
  !identical(seen$HOME, Sys.getenv("HOME")), grepl("job-inside-job-", seen$tmp, fixed = TRUE)
)
receipt <- json_read(file.path(folder, "process-inside-job.json"))
stopifnot(
  identical(receipt$execution, "process"), identical(receipt$image, declared), identical(receipt$exit_code, 0L),
  identical(receipt$running, FALSE), identical(receipt$timed_out, FALSE),
  identical(unlist(receipt$command), c("make", "inside-job", "JOB=cpue_a")),
  !file.exists(file.path(folder, "active-process-inside-job.json"))
)
rendering <- runtime_render(list(key = "cpue_a"), value$result, list(job = "cpue_a"), folder, runtime, sources)
stopifnot(
  identical(rendering$process$execution, "process"), is.null(rendering$container),
  all(c("process-inside-job.json", "process-render.json", "rendering.json") %in% unlist(rendering$artifacts)),
  !any(file.exists(file.path(folder, c("container-inside-job.json", "container-render.json"))))
)

# Field parity with a saved Docker run: only the documented execution fields differ.
example <- file.path(root, "docs/example/cpue_a")
if (file.exists(file.path(example, "record.json"))) {
  docker_record <- json_read(file.path(example, "record.json"))
  docker_receipt <- json_read(file.path(example, "container-inside-job.json"))
  same <- function(docker, process, fields) {
    found <- list(docker = setdiff(docker, process), process = setdiff(process, docker))
    if (!setequal(found$docker, fields$docker) || !setequal(found$process, fields$process)) {
      stop("Undocumented field difference: ", json_encode(found))
    }
  }
  fields <- runtime_execution_fields
  same(names(docker_receipt), names(receipt), fields$receipt)
  material <- runtime$descriptor[intersect(c("image", "image_id", "platform", "rootfs_diff_ids", "package_url", "repository", "commit", "entrypoint", "execution", "image_verification"), names(runtime$descriptor))]
  same(names(docker_record$runtime), names(material), fields$runtime)
  same(names(docker_record$software), names(runtime$software), fields$software)
  same(names(docker_record$execution$calculation), c("execution", "image", "image_verification", "exit_code", "started_at", "finished_at"), fields$calculation)
}

# Time limits and read-only sources hold without a container.
started <- proc.time()[["elapsed"]]
json_write(list(key = "cpue_a", x = 1, sleep = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 2), "(time limit)")
stopifnot(proc.time()[["elapsed"]] - started < 25, identical(json_read(file.path(folder, "process-inside-job.json"))$timed_out, TRUE))
json_write(list(key = "cpue_a", x = 1, write_source = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30), "changed its read-only source")
writeLines('runtime_info_scope <- "component_environment"', file.path(component, "R/adapter.R"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "unknown", 30), "Invalid Make target")

# Offline preparation keeps its catalogue checks in process mode.
Sys.setenv(PAPER_OFFLINE = "1")
catalogue <- file.path(fixture, "runtime-catalogue.json")
json_write(list(images = list(list(image = declared, platform = "linux/amd64"))), catalogue)
json_write(list("runtime-catalogue.json" = file_sha256(catalogue)), file.path(fixture, "SHA256SUMS.json"))
stopifnot(identical(prepare()$descriptor$execution, "process"))
cat(" ", file = catalogue, append = TRUE)
failure(prepare(), "checksum differs")
unlink(c(catalogue, file.path(fixture, "SHA256SUMS.json")))
Sys.setenv(PAPER_OFFLINE = "0")

# A saved release reproduces in process mode only inside its own preserved image.
preserved <- list(image = declared, platform = "linux/amd64", image_id = paste0("sha256:", strrep("c", 64L)))
stopifnot(identical(offline_image(preserved)$image, declared))
preserved$image <- image("b")
failure(offline_image(preserved), "declares image")
preserved$image <- preserved$image_id
failure(offline_image(preserved), "declares image")
cat("Process runtime: explicit selection, declared-image refusals, Make contract, receipts, field parity, time limit and read-only source passed. No Docker execution.\n")
