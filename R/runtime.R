# Run each analysis through its repository's Makefile and recorded Docker image.
.runtime_cache <- new.env(parent = emptyenv())

runtime_process <- function(command, args, timeout = 180, stdin = "") {
  out <- tempfile("runtime-out-")
  err <- tempfile("runtime-err-")
  on.exit(unlink(c(out, err)), add = TRUE)
  status <- suppressWarnings(system2(command, vapply(args, shQuote, character(1)),
    stdout = out, stderr = err, stdin = stdin, timeout = timeout
  ))
  list(
    status = as.integer(status), stdout = paste(readLines(out, warn = FALSE), collapse = "\n"),
    stderr = paste(readLines(err, warn = FALSE), collapse = "\n")
  )
}

runtime_checked <- function(command, args, timeout = 180) {
  result <- runtime_process(command, args, timeout)
  if (result$status != 0L) stop("Runtime command failed: ", command, "\n", substr(result$stderr, 1L, 2000L))
  result$stdout
}

runtime_image <- function(image, platform, pull = "missing", preserved = NULL) {
  registry <- is.character(image) && length(image) == 1L &&
    grepl("^[A-Za-z0-9][A-Za-z0-9._:/-]*@sha256:[a-f0-9]{64}$", image)
  config <- is.character(image) && length(image) == 1L && grepl("^sha256:[a-f0-9]{64}$", image)
  if (!registry && !config) stop("Use an immutable registry digest or a preserved Docker config ID")
  if (!identical(platform, "linux/amd64")) stop("The supplied workflow images require linux/amd64")
  if (!pull %in% c("missing", "never")) stop("Select missing or never for image retrieval")
  inspect <- runtime_process("docker", c("image", "inspect", image), timeout = 20)
  restored <- FALSE
  if (inspect$status != 0L && pull == "never" && !is.null(preserved)) {
    if (!identical(preserved$image, image) || !identical(preserved$platform, platform) ||
      !grepl("^sha256:[a-f0-9]{64}$", preserved$image_id %||% "")) {
      stop("Invalid preserved image identity")
    }
    inspect <- runtime_process("docker", c("image", "inspect", preserved$image_id), timeout = 20)
    restored <- inspect$status == 0L
  }
  if (inspect$status != 0L && registry && pull == "missing") {
    runtime_checked("docker", c("pull", "--platform", platform, image), timeout = 180)
    inspect <- runtime_process("docker", c("image", "inspect", image), timeout = 20)
  }
  if (inspect$status != 0L) stop("The recorded image is unavailable: ", image)
  info <- jsonlite::fromJSON(inspect$stdout, simplifyVector = FALSE)[[1L]]
  if (!identical(paste(info$Os, info$Architecture, sep = "/"), platform) ||
    !grepl("^sha256:[a-f0-9]{64}$", info$Id)) {
    stop("Docker image identity or platform differs")
  }
  if (registry && !image %in% unlist(info$RepoDigests, use.names = FALSE) && !restored) {
    stop("Registry digest was not verified")
  }
  if (config && !identical(image, info$Id)) stop("Preserved Docker config ID differs")
  if (!is.null(preserved) && (!identical(info$Id, preserved$image_id) ||
    !identical(unlist(info$RootFS$Layers, use.names = FALSE), unlist(preserved$rootfs_diff_ids, use.names = FALSE)))) {
    stop("Restored image config or layers differ from the runtime catalogue")
  }
  list(
    image = image, image_kind = if (registry) "registry_manifest" else "local_config",
    image_id = info$Id, platform = platform, rootfs_diff_ids = info$RootFS$Layers
  )
}

runtime_binding <- function(job, sources) {
  key <- job$key
  origin <- source_job(sources, key)
  config <- json_read(file.path(origin$root, "runtime.json"))
  if (!identical(config$schema_version, 1L) || !is.list(config$default) || !is.list(config$jobs)) {
    stop("Invalid runtime.json in ", origin$group)
  }
  entry <- modifyList(config$default, config$jobs[[key]] %||% list())
  overrides <- sources$runtime_overrides
  path <- file.path(sources$root, "runtime-overrides.json")
  if (is.null(overrides) && file.exists(path)) {
    overrides <- json_read(path)
    if (!identical(overrides$schema_version, 1L) || !is.list(overrides$jobs)) stop("Invalid runtime overrides")
    overrides <- overrides$jobs
  }
  if (identical(Sys.getenv("PAPER_OFFLINE"), "1") && file.exists(file.path(sources$root, "runtime-preserved.json"))) {
    preserved <- json_read(file.path(sources$root, "runtime-preserved.json"))
    if (!identical(preserved$schema_version, 1L) || !is.list(preserved$jobs)) stop("Invalid preserved job runtime")
    if (!is.null(preserved$jobs[[key]])) overrides[[key]] <- preserved$jobs[[key]]
  }
  entry <- modifyList(entry, overrides[[key]] %||% list())
  if (!setequal(names(entry), c("image", "platform", "package_url")) ||
    !is.character(entry$package_url) || length(entry$package_url) != 1L ||
    !grepl("^https://[A-Za-z0-9./_%~:@+-]+$", entry$package_url)) {
    stop("Invalid job runtime binding: ", key)
  }
  list(entry = entry, origin = origin)
}

# PAPER_RUNTIME selects how each job's Make target runs. "docker" (the default)
# starts one container per target from the recorded image. "process" is for a
# coordinator that already runs inside that image, for example a batch job on a
# cluster whose scheduler starts the container: each target then runs as a child
# process under the same contract, without container isolation.
runtime_mode <- function() {
  mode <- Sys.getenv("PAPER_RUNTIME", "docker")
  if (!mode %in% c("docker", "process")) stop("PAPER_RUNTIME must be docker or process, not \"", mode, "\"")
  mode
}

# The image this batch job declares it runs in. A scheduler's own record of the
# image, when one is readable (HTCondor's job ad), must agree with it.
runtime_declared_image <- function(entry) {
  declared <- Sys.getenv("PAPER_RUNTIME_DECLARED_IMAGE")
  if (!grepl("^[A-Za-z0-9][A-Za-z0-9._:/-]*@sha256:[a-f0-9]{64}$", declared)) {
    stop("The process runtime requires PAPER_RUNTIME_DECLARED_IMAGE: the registry digest of the image this job runs in")
  }
  if (!identical(declared, entry$image)) {
    stop("This batch job declares image ", declared, " but the job requires ", entry$image)
  }
  markers <- getOption("workflow.container_markers", c("/.dockerenv", "/run/.containerenv"))
  if (!any(file.exists(markers))) stop("The process runtime must run inside the declared container image")
  if (!identical(entry$platform, "linux/amd64") || !identical(R.version$arch, "x86_64") ||
      !identical(R.version$os, "linux-gnu")) {
    stop("The supplied workflow images require linux/amd64")
  }
  declared_by <- "environment"
  ad <- Sys.getenv("_CONDOR_JOB_AD")
  if (nzchar(ad) && file.exists(ad)) {
    lines <- readLines(ad, warn = FALSE)
    found <- sub('^(DockerImage|ContainerImage) *= *"(.*)"$', "\\2",
                 grep('^(DockerImage|ContainerImage) *= *"', lines, value = TRUE))
    # The container universe names Docker images with a docker:// prefix; other
    # sources (an image file, another registry protocol) cannot be compared.
    found <- sub("^docker://", "", found)
    other <- found[grepl("^[a-z][a-z0-9+.-]*://|^/", found)]
    if (length(other))
      stop("The scheduler records a non-Docker image source that cannot be compared with the declared digest: ",
           other[[1L]])
    if (length(found)) {
      if (!all(found == declared)) stop("The scheduler records image ", found[[1L]], " but the batch job declares ",
                                        declared)
      declared_by <- "environment and scheduler job ad"
    }
  }
  list(
    image = declared, image_kind = "declared", platform = entry$platform, execution = "process",
    image_verification = "declared-not-verified", declared_by = declared_by
  )
}

# Process mode cannot mount sources read-only. Before and after every target, each
# component checkout the run uses must hold exactly its pinned files and bytes
# (Git metadata aside in a Git checkout), so a job's write fails every later launch, as in Docker.
runtime_pins <- function(sources) {
  lapply(names(sources$repositories), function(group) {
    list(group = group, root = sources$repositories[[group]]$root, files = sources$files[[group]],
         git = !isTRUE(sources$snapshot))
  })
}
runtime_check_pins <- function(pins, job, target, phase) {
  problems <- character()
  for (pin in pins) {
    present <- list.files(pin$root, recursive = TRUE, all.files = TRUE, no.. = TRUE)
    # Only a Git checkout has Git metadata; in a snapshot a .git entry is an added file.
    if (isTRUE(pin$git)) present <- present[!grepl("^\\.git(/|$)", present)]
    expected <- names(pin$files)
    extra <- setdiff(present, expected)
    missing <- setdiff(expected, present)
    changed <- Filter(function(name) !identical(file_sha256(file.path(pin$root, name)), pin$files[[name]]),
                      intersect(expected, present))
    problems <- c(problems, if (length(extra)) paste0(pin$group, "/", extra, " (added)"),
      if (length(missing)) paste0(pin$group, "/", missing, " (missing)"),
      if (length(changed)) paste0(pin$group, "/", unlist(changed), " (changed)"))
  }
  if (length(problems)) {
    stop("Component sources differ from their pins ", phase, " Make target ", target, " of job ", job, ": ",
      paste(utils::head(problems, 10L), collapse = ", "),
      if (length(problems) > 10L) paste0(" and ", length(problems) - 10L, " more"))
  }
  invisible(TRUE)
}

# Stop a target's process group, named by its group file, if its time limiter still leads it.
runtime_stop_group <- function(group_file) {
  group <- if (file.exists(group_file)) suppressWarnings(as.integer(readLines(group_file, n = 1L, warn = FALSE))) else
    NA_integer_
  if (is.na(group)) return(invisible(FALSE))
  command <- tryCatch(suppressWarnings(readBin(file.path("/proc", group, "cmdline"), "raw", 4096L)),
                      error = function(e) raw())
  program <- if (length(command)) strsplit(rawToChar(replace(command, command == as.raw(0L), as.raw(32L))),
                                           " ")[[1L]][[1L]] else ""
  if (!grepl("(^|/)timeout$", program)) return(invisible(FALSE))
  # A negative process ID names the whole group (tools::pskill does not accept one).
  runtime_process("kill", c("-s", "TERM", "--", paste0("-", group)), timeout = 5)
  # Wait for the limiter to end (it forwards the signal), then stop anything left in the group.
  for (i in 1:50) {
    state <- tryCatch(suppressWarnings(readLines(file.path("/proc", group, "stat"), warn = FALSE)),
                      error = function(e) "")
    if (!length(state) || !nzchar(state[[1L]]) || grepl("^[0-9]+ \\(.*\\) Z", state[[1L]])) break
    Sys.sleep(0.1)
  }
  runtime_process("kill", c("-s", "KILL", "--", paste0("-", group)), timeout = 5)
  invisible(TRUE)
}

# Variables a target receives in process mode, besides the fixed ones below. Other
# image variables (for example MAKEFLAGS, CRAN, PYTHON*) are not passed: inside the
# coordinator they cannot be told apart from the batch job's or a parent make's.
# Thread counts are part of the contract, never passed through: a scheduler sets them
# to the slot's cores (HTCondor's STARTER_NUM_THREADS_ENV_VARS), while each Docker
# target gets one OpenMP and one OpenBLAS thread and no other thread variables.
runtime_process_passed <- c("PATH", "LANG", "LC_ALL", "TZ", "R_HOME", "R_VERSION")
runtime_process_threads <- c("OMP_NUM_THREADS=1", "OPENBLAS_NUM_THREADS=1")

runtime_launch_process <- function(root, folder, job, identity, target, timeout, pins) {
  if (!is.list(pins) || !length(pins)) stop("The process runtime requires the pinned component sources")
  scratch <- tempfile(paste0("job-", target, "-"))
  dir.create(scratch, mode = "0700")
  on.exit(unlink(scratch, recursive = TRUE, force = TRUE), add = TRUE)
  for (name in c("tmp", "cache", "data", "config", "home")) dir.create(file.path(scratch, name))
  # A fixed environment, as a container would have: no host library or profile paths.
  passed <- Sys.getenv(runtime_process_passed, unset = NA)
  passed <- passed[!is.na(passed)]
  variables <- c(
    paste0(names(passed), "=", passed), paste0("HOME=", file.path(scratch, "home")),
    paste0("TMPDIR=", file.path(scratch, "tmp")),
    paste0("XDG_CACHE_HOME=", file.path(scratch, "cache")), paste0("XDG_DATA_HOME=", file.path(scratch, "data")),
    paste0("XDG_CONFIG_HOME=", file.path(scratch, "config")),
    paste0("PAPER_RUNTIME_IMAGE=", identity$image), paste0("PAPER_RUNTIME_IMAGE_URL=", identity$package_url),
    runtime_process_threads
  )
  # A receipt of the other mode (for example seeded from saved results) does not describe this run.
  unlink(file.path(folder, paste0("container-", target, ".json")))
  runtime_check_pins(pins, job, target, "before")
  active <- file.path(folder, paste0("active-process-", target, ".json"))
  group <- file.path(folder, paste0("active-process-", target, ".pid"))
  # A group file left by an earlier target that ended without unwinding names no process of this one.
  unlink(group)
  json_write(list(job = job, image = identity$image, output = value_sha256(folder), group_file = basename(group)),
             active)
  # Leaving early (an error or a signal to the worker) must not leave the target running.
  on.exit({
    runtime_stop_group(group)
    unlink(c(active, group))
  }, add = TRUE)
  started <- Sys.time()
  # setsid gives the target its own process group, recorded so a cancel can stop all of it.
  result <- runtime_process("setsid", c("--wait",
    "sh", "-c", 'echo $$ > "$0" && exec "$@"', group,
    "timeout", "--kill-after=10", as.character(timeout), "env", "-i", "-C", root, variables,
    "make", "--no-print-directory", "--silent", target, paste0("JOB=", job),
    paste0("CONTEXT=", file.path(folder, "context.json")), paste0("OUT=", folder), paste0("REPORT_DIR=", folder)
  ), timeout = timeout + 30)
  stopped <- Sys.time()
  receipt <- list(
    job = job, target = target, execution = "process", image = identity$image,
    image_kind = identity$image_kind, image_verification = identity$image_verification,
    declared_by = identity$declared_by, platform = identity$platform,
    command = c("make", target, paste0("JOB=", job)),
    started_at = format(started, "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC"),
    finished_at = format(stopped, "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC"),
    exit_code = result$status, running = FALSE, timed_out = result$status %in% c(124L, 137L)
  )
  json_write(receipt, file.path(folder, paste0("process-", target, ".json")))
  writeLines(result$stdout, file.path(folder, paste0(target, ".stdout")))
  writeLines(result$stderr, file.path(folder, paste0(target, ".stderr")))
  runtime_check_pins(pins, job, target, "after")
  if (result$status != 0L) {
    stop("Job ", job, " failed in Make target ", target, if (receipt$timed_out) " (time limit)", ": ",
         substr(result$stderr, 1L, 2000L))
  }
  list(stdout = result$stdout, receipt = receipt)
}

# Docker launches keep their original call; only process launches carry the source pins.
runtime_target <- function(root, folder, job, identity, target, timeout, pins) {
  if (is.null(pins)) runtime_launch(root, folder, job, identity, target, timeout) else
    runtime_launch(root, folder, job, identity, target, timeout, pins = pins)
}

# Receipt file of one Make target, as named in result artifacts.
runtime_receipt <- function(target, identity) {
  paste0(if (identical(identity$execution, "process")) "process-" else "container-", target, ".json")
}

runtime_launch <- function(root, folder, job, identity, target, timeout = 180, pins = NULL) {
  if (identical(identity$execution, "process")) {
    root <- normalizePath(root, mustWork = TRUE)
    dir.create(folder, recursive = TRUE, showWarnings = FALSE)
    folder <- normalizePath(folder, mustWork = TRUE)
    if (!job %in% source_groups[[source_group(job)]] || !target %in% c("inside-job", "render", "info"))
      stop("Invalid Make target")
    return(runtime_launch_process(root, folder, job, identity, target, timeout, pins))
  }
  root <- normalizePath(root, mustWork = TRUE)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  folder <- normalizePath(folder, mustWork = TRUE)
  if (any(grepl("[,\n\r]", c(root, folder)))) stop("Docker source and output paths must not contain commas or newlines")
  if (!job %in% source_groups[[source_group(job)]] || !target %in% c("inside-job", "render", "info"))
    stop("Invalid Make target")
  unlink(file.path(folder, paste0("process-", target, ".json")))
  uid <- runtime_checked("id", "-u", 5)
  gid <- runtime_checked("id", "-g", 5)
  args <- c(
    "create", "--platform", identity$platform, "--network", "none", "--pull", "never",
    "--label", paste0("org.fisheries-workflow.job=", job),
    "--label", paste0("org.fisheries-workflow.output=", value_sha256(folder)),
    "--cpus", Sys.getenv("PAPER_JOB_CPUS", "1"), "--memory", Sys.getenv("PAPER_JOB_MEMORY", "2g"),
    "--user", paste(uid, gid, sep = ":"), "--read-only", "--cap-drop", "ALL",
    "--security-opt", "no-new-privileges", "--tmpfs", "/tmp:rw,nosuid,nodev,size=1g,mode=1777",
    "--mount", paste0("type=bind,src=", root, ",dst=/repo,readonly"),
    "--mount", paste0("type=bind,src=", folder, ",dst=/io"), "--workdir", "/repo",
    "--env", paste0("PAPER_RUNTIME_IMAGE=", identity$image),
    "--env", paste0("PAPER_RUNTIME_IMAGE_ID=", identity$image_id),
    "--env", paste0("PAPER_RUNTIME_IMAGE_URL=", identity$package_url),
    "--env", "XDG_CACHE_HOME=/tmp/cache", "--env", "XDG_DATA_HOME=/tmp/data", "--env", "XDG_CONFIG_HOME=/tmp/config",
    "--env", "OMP_NUM_THREADS=1", "--entrypoint", "make", identity$image_id,
    "--no-print-directory", "--silent", target, paste0("JOB=", job), "CONTEXT=/io/context.json", "OUT=/io",
    "REPORT_DIR=/io"
  )
  id <- trimws(runtime_checked("docker", args, 30))
  if (!grepl("^[a-f0-9]{64}$", id)) stop("Docker did not return a container ID")
  active <- file.path(folder, paste0("active-container-", target, ".json"))
  json_write(list(
    job = job, container_id = id, image_id = identity$image_id,
    output = value_sha256(folder)
  ), active)
  on.exit(
    {
      runtime_process("docker", c("rm", "--force", id), timeout = 20)
      unlink(active)
    },
    add = TRUE
  )
  actual <- jsonlite::fromJSON(runtime_checked("docker", c("inspect", id), 20), simplifyVector = FALSE)[[1L]]
  if (!identical(actual$Image, identity$image_id)) stop("Created container uses a different image")
  started <- Sys.time()
  result <- runtime_process("docker", c("start", "--attach", id), timeout)
  stopped <- Sys.time()
  state <- jsonlite::fromJSON(runtime_checked("docker", c("inspect", id), 20), simplifyVector = FALSE)[[1L]]$State
  receipt <- list(
    job = job, target = target, container_id = id, image = identity$image,
    image_kind = identity$image_kind, image_id = actual$Image, platform = identity$platform,
    rootfs_diff_ids = identity$rootfs_diff_ids, command = c("make", target, paste0("JOB=", job)),
    started_at = format(started, "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC"),
    finished_at = format(stopped, "%Y-%m-%dT%H:%M:%OS3Z", tz = "UTC"),
    exit_code = state$ExitCode, running = state$Running, docker_status = result$status
  )
  json_write(receipt, file.path(folder, paste0("container-", target, ".json")))
  writeLines(result$stdout, file.path(folder, paste0(target, ".stdout")))
  writeLines(result$stderr, file.path(folder, paste0(target, ".stderr")))
  if (result$status != 0L || isTRUE(state$Running) || state$ExitCode != 0L) {
    stop("Job ", job, " failed in Make target ", target, ": ", substr(result$stderr, 1L, 2000L))
  }
  list(stdout = result$stdout, receipt = receipt)
}

runtime_inventory_scope <- function(root) {
  # Read the opt-in declaration without running repository code on the host.
  expressions <- parse(file.path(root, "R/adapter.R"), keep.source = FALSE)
  declarations <- Filter(function(value) {
    is.call(value) &&
      identical(value[[1L]], as.name("<-")) && length(value) == 3L &&
      identical(value[[2L]], as.name("runtime_info_scope"))
  }, as.list(expressions))
  if (length(declarations) == 1L &&
    identical(declarations[[1L]][[3L]], "component_environment")) {
    "component_environment"
  } else {
    "job"
  }
}

runtime_prepare <- function(job, sources, output) {
  binding <- runtime_binding(job, sources)
  entry <- binding$entry
  origin <- binding$origin
  declared <- unlist(json_read(file.path(origin$root, "SOURCE.json"))$jobs, use.names = FALSE)
  if (!job$key %in% declared) stop("Runtime job is not declared by its component: ", job$key)
  scope <- runtime_inventory_scope(origin$root)
  offline <- identical(Sys.getenv("PAPER_OFFLINE"), "1")
  preserved <- NULL
  catalogue <- file.path(sources$root, "runtime-catalogue.json")
  if (offline && file.exists(catalogue)) {
    sums <- json_read(file.path(sources$root, "SHA256SUMS.json"))
    if (!identical(file_sha256(catalogue), sums[["runtime-catalogue.json"]])) stop("Runtime catalogue checksum differs")
    matches <- Filter(function(value) {
      identical(value$image, entry$image) &&
        identical(value$platform, entry$platform)
    }, json_read(catalogue)$images)
    if (length(matches) != 1L) stop("Runtime catalogue must identify exactly one preserved image")
    preserved <- matches[[1L]]
  }
  mode <- runtime_mode()
  pull <- if (mode == "process") "none" else if (offline) "never" else Sys.getenv("PAPER_DOCKER_PULL", "missing")
  # Only an explicit component-wide inventory can serve another declared job.
  # Image bindings, source pins, probe code and preserved-image checks stay distinct.
  probe_files <- c("Makefile", "R/adapter.R", "scripts/info.R", "SOURCE.json")
  material <- list(
    contract = 1L, scope = scope,
    job = if (scope == "job") job$key else NULL, entry = entry,
    source = origin[c("group", "repository", "commit")],
    files = sources$files[[origin$group]],
    probe = setNames(lapply(probe_files, function(name) file_sha256(file.path(origin$root, name))), probe_files),
    offline = offline, pull = pull, preserved = preserved
  )
  # Docker probe keys stay as they were; only a process probe adds its mode.
  if (mode == "process") material$execution <- list(mode = mode, declared = Sys.getenv("PAPER_RUNTIME_DECLARED_IMAGE"))
  probe_key <- value_sha256(material)
  pins <- if (mode == "process") runtime_pins(sources)
  if (exists(probe_key, envir = .runtime_cache, inherits = FALSE)) {
    value <- get(probe_key, envir = .runtime_cache, inherits = FALSE)
    value$root <- origin$root
    value$pins <- pins
    return(value)
  }
  identity <- c(if (mode == "process") runtime_declared_image(entry) else runtime_image(
    entry$image, entry$platform,
    pull, preserved
  ), list(package_url = entry$package_url))
  probe <- file.path(output, ".runtime", probe_key)
  result <- runtime_target(binding$origin$root, probe, job$key, identity, "info", 40, pins)
  native <- jsonlite::fromJSON(result$stdout, simplifyVector = FALSE)
  if (!is.list(native) || !is.character(native$r) || !is.character(native$quarto))
    stop("Runtime did not identify R and Quarto")
  if (scope == "component_environment" && !identical(native$scope, scope)) {
    stop("Runtime did not confirm its declared component environment inventory")
  }
  descriptor <- c(identity, list(entrypoint = "Makefile:inside-job", rendering_entrypoint = "Makefile:render"))
  # A process run has no image config ID or layers; those fields are left out, not null.
  software <- c(native, Filter(Negate(is.null), list(
    container = identity$image, image_id = identity$image_id,
    image_kind = identity$image_kind, platform = identity$platform, rootfs_diff_ids = identity$rootfs_diff_ids
  )), identity[intersect(c("execution", "image_verification", "declared_by"), names(identity))])
  value <- list(
    descriptor = descriptor, software = software, root = binding$origin$root,
    source = binding$origin[c("repository", "commit")]
  )
  assign(probe_key, value, envir = .runtime_cache)
  value$pins <- pins
  value
}

runtime_calculate <- function(job, context, folder, runtime) {
  context$sources <- NULL
  json_write(context, file.path(folder, "context.json"))
  response <- file.path(folder, "response.json")
  if (file.exists(response)) unlink(response)
  runtime_target(runtime$root, folder, job$key, runtime$descriptor, "inside-job", 180, runtime$pins)
  value <- json_read(response)
  if (!is.list(value) || !setequal(names(value), c("result", "effects")) || !is.list(value$result) ||
      !is.list(value$effects)) {
    stop("Job must return result and effects JSON objects: ", job$key)
  }
  json_finite(value)
  value
}

runtime_render <- function(job, result, record, folder, runtime, sources) {
  record$report_rendering <- list(runtime = runtime$descriptor, calculation = "R", engine = "Quarto")
  json_write(list(result = result, record = record), file.path(folder, "report-data.json"))
  receipt <- file.path(folder, "rendering.json")
  if (file.exists(receipt)) unlink(receipt)
  launch <- runtime_target(runtime$root, folder, job$key, runtime$descriptor, "render", 150, runtime$pins)
  rendering <- json_read(receipt)
  if (!isTRUE(rendering$quarto_executed) || !is.character(rendering$version) ||
    !file.exists(file.path(folder, "report.pdf"))) {
    stop("Quarto rendering did not complete: ", job$key)
  }
  con <- file(file.path(folder, "report.pdf"), "rb")
  header <- readChar(con, 5L, useBytes = TRUE)
  close(con)
  if (!identical(header, "%PDF-")) stop("Quarto did not produce a PDF: ", job$key)
  rendering$runtime <- runtime$descriptor
  if (identical(runtime$descriptor$execution, "process")) rendering$process <- launch$receipt else
    rendering$container <- launch$receipt
  receipts <- vapply(c("inside-job", "render"), runtime_receipt, character(1), identity = runtime$descriptor,
                     USE.NAMES = FALSE)
  rendering$artifacts <- unique(c(unlist(rendering$artifacts, use.names = FALSE), "rendering.json", receipts))
  for (name in rendering$artifacts) if (!file.exists(file.path(folder, name))) stop("Missing result artifact: ", name)
  rendering
}

runtime_cancel <- function(job, folder, runtime) {
  folder <- normalizePath(folder, mustWork = TRUE)
  # A process target runs in its own process group (see runtime_launch_process). Its worker
  # stops the group when it unwinds; this covers a worker that ended without unwinding.
  if (identical(runtime$descriptor$execution, "process")) {
    for (target in c("inside-job", "render")) {
      active <- file.path(folder, paste0("active-process-", target, ".json"))
      if (!file.exists(active)) next
      receipt <- json_read(active)
      if (!identical(receipt$job, job$key) || !identical(receipt$output, value_sha256(folder)) ||
        !identical(receipt$group_file, paste0("active-process-", target, ".pid"))) {
        stop("Invalid active process receipt")
      }
      group_file <- file.path(folder, receipt$group_file)
      runtime_stop_group(group_file)
      unlink(c(active, group_file))
    }
    return(invisible(NULL))
  }
  for (target in c("inside-job", "render")) {
    active <- file.path(folder, paste0("active-container-", target, ".json"))
    if (!file.exists(active)) next
    receipt <- json_read(active)
    if (!identical(receipt$job, job$key) || !identical(receipt$output, value_sha256(folder)) ||
      !grepl("^[a-f0-9]{64}$", receipt$container_id %||% "")) {
      stop("Invalid active container receipt")
    }
    found <- runtime_process("docker", c("inspect", receipt$container_id), 20)
    if (found$status == 0L) {
      actual <- jsonlite::fromJSON(found$stdout, simplifyVector = FALSE)[[1L]]
      labels <- actual$Config$Labels
      if (!identical(actual$Image, receipt$image_id) ||
        !identical(labels[["org.fisheries-workflow.job"]], job$key) ||
        !identical(labels[["org.fisheries-workflow.output"]], receipt$output)) {
        stop("Refusing to cancel a container outside this job")
      }
      runtime_checked("docker", c("rm", "--force", receipt$container_id), 20)
    }
    unlink(active)
  }
  invisible(NULL)
}
