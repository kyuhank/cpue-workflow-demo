#!/usr/bin/env Rscript
# The process runtime: explicit selection, declared-image checks and the same Make
# contract as a container. Runs a small fixture component; no Docker execution.
if (!identical(Sys.info()[["sysname"]], "Linux") || !identical(R.version$arch, "x86_64")) {
  cat("Process runtime tests skipped: they need a Linux x86_64 host (setsid, /proc, the image platform).\n")
  quit(status = 0L)
}
script <- sub("^--file=", "", commandArgs()[startsWith(commandArgs(), "--file=")][[1L]])
root <- normalizePath(file.path(dirname(script), ".."), mustWork = TRUE)
source(file.path(root, "R/sources.R"))
source(file.path(root, "R/runtime.R"))
source(file.path(root, "R/workflow.R"))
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
threads <- c("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS", "OMP_THREAD_LIMIT")
saved_env <- Sys.getenv(c("PAPER_RUNTIME", "PAPER_RUNTIME_DECLARED_IMAGE", "PAPER_OFFLINE", "PAPER_DOCKER_PULL", "_CONDOR_JOB_AD", "R_LIBS_USER", threads), unset = NA)
restore_env <- function() for (name in names(saved_env)) if (is.na(saved_env[[name]])) Sys.unsetenv(name) else do.call(Sys.setenv, as.list(saved_env[name]))
Sys.setenv(PAPER_OFFLINE = "0")
Sys.unsetenv(c("PAPER_RUNTIME", "PAPER_RUNTIME_DECLARED_IMAGE", "PAPER_DOCKER_PULL", "_CONDOR_JOB_AD"))

# Docker mode is unchanged by this runtime: probe key, descriptor, software, the
# signature material and the rendering record hash as before process mode existed
# (fingerprints taken from the coordinator before the change, same fixture).
local({
  fixture <- tempfile("docker-parity-")
  dir.create(fixture)
  on.exit(unlink(fixture, recursive = TRUE), add = TRUE)
  rm(list = ls(.runtime_cache), envir = .runtime_cache)
  component <- file.path(fixture, "cpue")
  dir.create(file.path(component, "R"), recursive = TRUE)
  dir.create(file.path(component, "scripts"))
  writeLines("info:", file.path(component, "Makefile"))
  writeLines('runtime_info_scope <- "component_environment"', file.path(component, "R/adapter.R"))
  writeLines("# info", file.path(component, "scripts/info.R"))
  json_write(list(schema_version = 1L, default = entry, jobs = json_object()), file.path(component, "runtime.json"))
  json_write(list(jobs = source_groups$cpue), file.path(component, "SOURCE.json"))
  sources <- new.env(parent = emptyenv())
  sources$root <- fixture
  sources$repositories <- list(cpue = list(root = component, repository = "https://example.org/cpue", commit = strrep("a", 40L)))
  sources$files <- list(cpue = list("R/adapter.R" = file_sha256(file.path(component, "R/adapter.R"))))
  saved <- mget(c("source_job", "runtime_image", "runtime_launch"), envir = globalenv())
  on.exit(for (name in names(saved)) assign(name, saved[[name]], envir = globalenv()), add = TRUE)
  source_job <<- function(sources, key) c(list(group = source_group(key)), sources$repositories[[source_group(key)]])
  runtime_image <<- function(image, platform, pull = "missing", preserved = NULL) list(
    image = image, image_kind = "registry_manifest", image_id = paste0("sha256:", strrep("c", 64L)),
    platform = platform, rootfs_diff_ids = list(paste0("sha256:", strrep("d", 64L)))
  )
  runtime_launch <<- function(root, folder, job, identity, target, timeout = 180, ...) {
    dir.create(folder, recursive = TRUE, showWarnings = FALSE)
    if (target == "info") {
      return(list(stdout = '{"schema_version":1,"scope":"component_environment","r":"4.6.0","r_platform":"x86_64-pc-linux-gnu","quarto":"1.9.37","packages":{"jsonlite":"2.0.0"}}'))
    }
    writeLines("%PDF-1.7", file.path(folder, "report.pdf"))
    for (name in c("container-inside-job.json", "container-render.json")) writeLines("{}", file.path(folder, name))
    json_write(list(quarto_executed = TRUE, version = "1.9.37", artifacts = list("report.pdf")), file.path(folder, "rendering.json"))
    list(stdout = "", receipt = list(job = job, target = target, container_id = strrep("e", 64L), image = identity$image, image_id = identity$image_id))
  }
  runtime <- runtime_prepare(list(key = "cpue_a"), sources, file.path(fixture, "runs"))
  folder <- file.path(fixture, "runs", "cpue_a")
  dir.create(folder, recursive = TRUE)
  rendering <- runtime_render(list(key = "cpue_a"), list(value = 1), list(job = "cpue_a"), folder, runtime, sources)
  stopifnot(
    identical(ls(.runtime_cache), "b83f3415c80adaf71bb2503f140ddf0f3b807de03b8314163edf23993c69b61a"),
    identical(value_sha256(runtime$descriptor), "71654afc7e51433b36d30b31de3ca5a4d86ea9d698576e111f2c6f446a7c2a45"),
    identical(value_sha256(runtime$software), "b024007b2c70a8bbc916ff99d7fd77b3178c8115754c6625846e638bf77a3917"),
    identical(value_sha256(workflow_runtime_material(runtime)), "277587c444c038a9c7fb4ec8d6c64da07854d2a7a5cc095a58951c42f83c82dd"),
    identical(value_sha256(rendering), "5b6ff50a9b7a977836a3adae24611d9d6659ebaa82e23bd7ea401a0e113511d5"),
    is.null(runtime$pins)
  )
  rm(list = ls(.runtime_cache), envir = .runtime_cache)
})

fixture <- tempfile("process-runtime-")
dir.create(fixture)
marker <- file.path(fixture, "dockerenv")
writeLines("", marker)
options(workflow.container_markers = marker)
on.exit({
  restore_env()
  unlink(fixture, recursive = TRUE)
}, add = TRUE)

# Two components; the fixture targets use base R only (the child sees no host library paths).
component <- file.path(fixture, "cpue")
other <- file.path(fixture, "assessment")
for (folder in c("R", "scripts")) dir.create(file.path(component, folder), recursive = TRUE)
dir.create(file.path(other, "R"), recursive = TRUE)
writeLines("# other component", file.path(other, "R/assessment.R"))
writeLines(c(
  "JOB ?=", "CONTEXT ?=", "OUT ?=", "REPORT_DIR ?=", "export JOB CONTEXT OUT REPORT_DIR",
  "info:", "\t@Rscript --vanilla scripts/info.R",
  "inside-job:", "\t@env > \"$$OUT/child-env.txt\"", "\t@Rscript --vanilla scripts/run-job.R",
  "render:", "\t@Rscript --vanilla scripts/render.R"
), file.path(component, "Makefile"))
writeLines('runtime_info_scope <- "component_environment"', file.path(component, "R/adapter.R"))
writeLines('cat(\'{"schema_version":1,"r":"\', as.character(getRversion()), \'","r_platform":"\', R.version$platform, \'","quarto":"fixture","scope":"component_environment","packages":{"base":"x"}}\', sep = "")', file.path(component, "scripts/info.R"))
writeLines(c(
  'context <- paste(readLines(Sys.getenv("CONTEXT"), warn = FALSE), collapse = "")',
  'if (grepl(\'"sleep":true\', context)) { Sys.sleep(30); writeLines("late", file.path(Sys.getenv("OUT"), "sleep-late.txt")) }',
  'if (grepl(\'"cancel":true\', context)) { Sys.sleep(4); writeLines("late", file.path(Sys.getenv("OUT"), "late.txt")) }',
  'if (grepl(\'"write_source":true\', context)) writeLines("changed", "R/adapter.R")',
  'if (grepl(\'"cache":true\', context) && !file.exists("cache.txt")) writeLines("cache", "cache.txt")',
  'if (grepl(\'"other":true\', context)) writeLines("changed", "../assessment/R/assessment.R")',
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
pin <- function(folder) {
  names <- list.files(folder, recursive = TRUE, all.files = TRUE)
  stats::setNames(lapply(file.path(folder, names), file_sha256), names)
}
sources <- new.env(parent = emptyenv())
sources$root <- fixture
sources$repositories <- list(
  cpue = list(root = component, repository = "https://example.org/cpue", commit = strrep("a", 40L)),
  assessment = list(root = other, repository = "https://example.org/assessment", commit = strrep("b", 40L))
)
sources$files <- list(cpue = pin(component), assessment = pin(other))
source_job <- function(sources, key) c(list(group = source_group(key)), sources$repositories[[source_group(key)]])
reset <- function() rm(list = ls(.runtime_cache), envir = .runtime_cache)
prepare <- function(key = "cpue_a") {
  reset()
  runtime_prepare(list(key = key), sources, file.path(fixture, "runs"))
}

# Selection is explicit: unset means Docker, unknown names are refused and shown.
stopifnot(identical(runtime_mode(), "docker"))
runtime_image <- function(...) stop("docker path selected")
failure(prepare(), "docker path selected")
Sys.setenv(PAPER_RUNTIME = "Process")
failure(runtime_mode(), 'not "Process"')
Sys.setenv(PAPER_RUNTIME = "")
failure(runtime_mode(), 'not ""')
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
Sys.setenv("_CONDOR_JOB_AD" = ad)
writeLines(c('Cmd = "/bin/sh"', paste0('DockerImage = "', image("c"), '"')), ad)
failure(prepare(), "scheduler records image")
writeLines(c('Cmd = "/bin/sh"', 'ContainerImage = "/images/runtime.sif"'), ad)
failure(prepare(), "non-Docker image source")
writeLines(c('Cmd = "/bin/sh"', paste0('ContainerImage = "docker://', declared, '"')), ad)
stopifnot(identical(prepare()$descriptor$declared_by, "environment and scheduler job ad"))
writeLines(c('Cmd = "/bin/sh"', paste0('DockerImage = "', declared, '"')), ad)
stopifnot(!dir.exists(file.path(fixture, "runs", "cpue_a")))

# Calculation and rendering follow the container contract, whatever the scheduler sets.
Sys.setenv(R_LIBS_USER = file.path(fixture, "host-library"), OMP_NUM_THREADS = "4", OPENBLAS_NUM_THREADS = "4", MKL_NUM_THREADS = "4", OMP_THREAD_LIMIT = "4")
runtime <- prepare()
stopifnot(
  identical(runtime$descriptor$execution, "process"), identical(runtime$descriptor$image, declared),
  identical(runtime$descriptor$image_verification, "declared-not-verified"),
  identical(runtime$descriptor$declared_by, "environment and scheduler job ad"),
  is.null(runtime$descriptor$image_id), is.null(runtime$descriptor$rootfs_diff_ids),
  identical(runtime$software$container, declared), identical(runtime$software$execution, "process"),
  identical(runtime$software$quarto, "fixture"), length(runtime$pins) == 2L
)
folder <- file.path(fixture, "runs", "cpue_a")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
writeLines("{}", file.path(folder, "container-inside-job.json"))
value <- runtime_calculate(list(key = "cpue_a"), list(key = "cpue_a", x = 21), folder, runtime)
seen <- value$result$seen
real_folder <- normalizePath(folder)
stopifnot(
  identical(as.numeric(value$result$value), 42),
  identical(seen$JOB, "cpue_a"), identical(seen$OMP_NUM_THREADS, "1"), identical(seen$PAPER_RUNTIME_IMAGE, declared),
  identical(seen$PAPER_RUNTIME_IMAGE_URL, entry$package_url), !grepl("host-library", seen$R_LIBS_USER, fixed = TRUE),
  identical(seen$OUT, real_folder), identical(seen$REPORT_DIR, real_folder),
  identical(normalizePath(seen$cwd), normalizePath(component)),
  !identical(seen$HOME, Sys.getenv("HOME")), grepl("job-inside-job-", seen$tmp, fixed = TRUE),
  !file.exists(file.path(folder, "container-inside-job.json"))
)
# The exact environment of a target: the documented pass-through variables present here,
# the fixed contract variables, the component's exported Make variables, and what make
# and the shell add themselves.
lines <- grep("^[A-Za-z_][A-Za-z0-9_]*=", readLines(file.path(folder, "child-env.txt"), warn = FALSE), value = TRUE)
child <- sub("=.*$", "", lines)
values <- stats::setNames(sub("^[^=]*=", "", lines), child)
stopifnot(
  identical(values[["OMP_NUM_THREADS"]], "1"), identical(values[["OPENBLAS_NUM_THREADS"]], "1"),
  !any(c("MKL_NUM_THREADS", "OMP_THREAD_LIMIT") %in% child)
)
expected <- c(
  intersect(runtime_process_passed, names(Sys.getenv())),
  "HOME", "TMPDIR", "XDG_CACHE_HOME", "XDG_DATA_HOME", "XDG_CONFIG_HOME", "PAPER_RUNTIME_IMAGE", "PAPER_RUNTIME_IMAGE_URL",
  "OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "JOB", "CONTEXT", "OUT", "REPORT_DIR"
)
added <- c("MAKEFLAGS", "MAKELEVEL", "MFLAGS", "MAKEOVERRIDES", "MAKE_TERMOUT", "MAKE_TERMERR", "PWD", "OLDPWD", "SHLVL", "_")
if (!all(expected %in% child) || length(setdiff(child, c(expected, added)))) stop("Unexpected target environment: ", paste(setdiff(child, c(expected, added)), collapse = " "), " missing: ", paste(setdiff(expected, child), collapse = " "))
receipt <- json_read(file.path(folder, "process-inside-job.json"))
stopifnot(
  identical(receipt$execution, "process"), identical(receipt$image, declared), identical(receipt$exit_code, 0L),
  identical(receipt$running, FALSE), identical(receipt$timed_out, FALSE),
  identical(unlist(receipt$command), c("make", "inside-job", "JOB=cpue_a")),
  !any(file.exists(file.path(folder, c("active-process-inside-job.json", "active-process-inside-job.pid"))))
)
rendering <- runtime_render(list(key = "cpue_a"), value$result, list(job = "cpue_a"), folder, runtime, sources)
stopifnot(
  identical(rendering$process$execution, "process"), is.null(rendering$container),
  all(c("process-inside-job.json", "process-render.json", "rendering.json") %in% unlist(rendering$artifacts)),
  !any(file.exists(file.path(folder, c("container-inside-job.json", "container-render.json"))))
)

# Field parity with a saved Docker run: only these execution fields differ.
execution_fields <- list(
  receipt = list(docker = c("container_id", "docker_status", "image_id", "rootfs_diff_ids"), process = c("execution", "image_verification", "declared_by", "timed_out")),
  runtime = list(docker = c("image_id", "rootfs_diff_ids"), process = c("execution", "image_verification")),
  software = list(docker = c("image_id", "rootfs_diff_ids"), process = c("execution", "image_verification", "declared_by"))
)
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
  same(names(docker_receipt), names(receipt), execution_fields$receipt)
  same(names(docker_record$runtime), names(workflow_runtime_material(runtime)$descriptor), execution_fields$runtime)
  same(names(docker_record$software), names(runtime$software), execution_fields$software)
}

# Sources must equal their pins before and after every target, in every component:
# a written file fails this launch and every later one, as a read-only mount would.
json_write(list(key = "cpue_a", x = 1, cache = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30, runtime$pins), "cpue/cache.txt (added)")
stopifnot(file.exists(file.path(folder, "process-inside-job.json")), file.exists(file.path(folder, "inside-job.stderr")))
json_write(list(key = "cpue_a", x = 1, cache = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30, runtime$pins), "before Make target inside-job of job cpue_a: cpue/cache.txt (added)")
unlink(file.path(component, "cache.txt"))
# Git metadata is exempt only in a Git checkout; in a snapshot it is an added file.
dir.create(file.path(component, ".git"))
writeLines("ref", file.path(component, ".git", "HEAD"))
sources$snapshot <- TRUE
failure(runtime_check_pins(runtime_pins(sources), "cpue_a", "inside-job", "before"), "cpue/.git/HEAD (added)")
sources$snapshot <- FALSE
stopifnot(isTRUE(runtime_check_pins(runtime_pins(sources), "cpue_a", "inside-job", "before")))
unlink(file.path(component, ".git"), recursive = TRUE)
sources$snapshot <- NULL
json_write(list(key = "cpue_a", x = 1, write_source = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30, runtime$pins), "cpue/R/adapter.R (changed)")
writeLines('runtime_info_scope <- "component_environment"', file.path(component, "R/adapter.R"))
json_write(list(key = "cpue_a", x = 1, other = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30, runtime$pins), "assessment/R/assessment.R (changed)")
writeLines("# other component", file.path(other, "R/assessment.R"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30, NULL), "requires the pinned component sources")
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "unknown", 30, runtime$pins), "Invalid Make target")

# A stale group file never points a launch at another process group.
bystander <- file.path(fixture, "bystander.pid")
system2("setsid", c("sh", "-c", shQuote('echo $$ > "$0" && exec timeout 60 sleep 60'), bystander), wait = FALSE)
for (i in 1:100) if (file.exists(bystander) && length(readLines(bystander, warn = FALSE))) break else Sys.sleep(0.05)
other_group <- as.integer(readLines(bystander, warn = FALSE))
writeLines(as.character(other_group), file.path(folder, "active-process-inside-job.pid"))
json_write(list(key = "cpue_a", x = 1), file.path(folder, "context.json"))
invisible(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 30, runtime$pins))
stopifnot(file.exists(file.path("/proc", other_group)), !file.exists(file.path(folder, "active-process-inside-job.pid")))
system2("sh", c("-c", shQuote(paste("kill -s KILL --", -other_group))))

# A process-mode result is refused clearly by every bundle or site build.
bundled <- new.env(parent = emptyenv())
bundled$records <- list(cpue_a = list(
  runtime = workflow_runtime_material(runtime)$descriptor, software = runtime$software, run_id = "Run 01 (round 1)",
  report_rendering = list(runtime = runtime$descriptor)
))
failure(workflow_runtime_catalogue(bundled), "process-mode result cannot be bundled")

# Time limit.
started <- proc.time()[["elapsed"]]
json_write(list(key = "cpue_a", x = 1, sleep = TRUE), file.path(folder, "context.json"))
failure(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 2, runtime$pins), "(time limit)")
stopifnot(proc.time()[["elapsed"]] - started < 25, identical(json_read(file.path(folder, "process-inside-job.json"))$timed_out, TRUE))

# Cancelling stops the whole target, not only the coordinator's worker.
unlink(file.path(folder, "late.txt"))
json_write(list(key = "cpue_a", x = 1, cancel = TRUE), file.path(folder, "context.json"))
worker <- parallel::mcparallel(runtime_launch(component, folder, "cpue_a", runtime$descriptor, "inside-job", 60, runtime$pins), silent = TRUE)
group_file <- file.path(folder, "active-process-inside-job.pid")
for (i in 1:100) if (file.exists(group_file) && length(readLines(group_file, warn = FALSE))) break else Sys.sleep(0.05)
group <- as.integer(readLines(group_file, warn = FALSE))
# As in workflow_run: signal the worker, then cancel at once (a worker blocked on its
# target does not unwind until the target ends).
tools::pskill(worker$pid, 15L)
runtime_cancel(list(key = "cpue_a"), folder, runtime)
invisible(parallel::mccollect(worker, wait = TRUE))
Sys.sleep(5)
alive <- system2("sh", c("-c", shQuote(paste("kill -0 --", -group, "2>/dev/null"))), stdout = FALSE, stderr = FALSE) == 0L
stopifnot(!file.exists(file.path(folder, "late.txt")), !alive, !file.exists(group_file), !file.exists(file.path(folder, "active-process-inside-job.json")))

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

# A saved release reproduces in process mode only inside its own preserved image, and says so.
preserved <- list(image = declared, platform = "linux/amd64", image_id = paste0("sha256:", strrep("c", 64L)))
stopifnot(identical(offline_image(preserved)$image, declared), grepl("not verified", offline_runtime_statement(), fixed = TRUE))
preserved$image <- image("b")
failure(offline_image(preserved), "declares image")
preserved$image <- preserved$image_id
failure(offline_image(preserved), "declares image")
Sys.setenv(PAPER_RUNTIME = "docker")
stopifnot(identical(offline_runtime_statement(), "Verified preserved files and every required runtime.\n"))

# Command-line selection and refusals happen before any work.
rscript <- file.path(R.home("bin"), "Rscript")
cli <- function(script, args, mode = NULL) {
  env <- if (is.null(mode)) character() else paste0("PAPER_RUNTIME=", mode)
  output <- suppressWarnings(system2(rscript, c("--vanilla", file.path(root, script), args), stdout = TRUE, stderr = TRUE, env = env))
  paste(output, collapse = "\n")
}
Sys.unsetenv("PAPER_RUNTIME")
stopifnot(
  grepl('not "bogus"', cli("scripts/run-workflow.R", c("plan", "--runtime", "bogus", "--output", file.path(fixture, "cli")))),
  grepl("cannot be bundled", cli("scripts/run-workflow.R", c("run", "--runtime", "process", "--bundle", file.path(fixture, "x.zip"), "--output", file.path(fixture, "cli")))),
  grepl("Image archives require Docker", cli("scripts/offline.R", c("archive-save", file.path(fixture, "archive")), "process")),
  !dir.exists(file.path(fixture, "cli")), !file.exists(file.path(fixture, "x.zip"))
)
restore_env()
cat("Process runtime: Docker fingerprints unchanged; explicit selection, declared-image refusals, exact child environment, receipts, field parity, pinned sources across components and launches, time limit, cancel and command-line refusals passed. No Docker execution.\n")
