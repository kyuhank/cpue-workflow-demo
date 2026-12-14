#!/usr/bin/env Rscript
# Size budget for the hosted finish body, measured on the saved 22-job example.
# The service (paper-api) rejects request text over 16,000,000 bytes. The budget
# stops 1.5 MB short of it, so growth fails here before it fails a hosted run.
# Preserved public inputs (4.0 MB) and reference results (3.5 MB) alone take
# about 10 MB as base64. Requires `make hydrate-sources`.
script <- sub("^--file=", "", commandArgs()[startsWith(commandArgs(), "--file=")][[1L]])
root <- normalizePath(file.path(dirname(script), ".."), mustWork = TRUE)
setwd(root)
options(workflow.root = root)
for (name in c("sources", "inputs", "workflow", "runtime", "cloud")) source(file.path(root, "R", paste0(name, ".R")))
source(file.path(root, "scripts/release.R"))
workflow_require()
budget <- 14500000L
service_limit <- 16000000L

example <- file.path(root, "docs/example")
state <- json_read(file.path(example, "state.json"))
stopifnot(identical(state$schema_version, 2L), length(state$records) == 22L)
directory <- tempfile("payload-run-")
dir.create(directory)
on.exit(unlink(directory, recursive = TRUE), add = TRUE)
for (key in names(state$records)) stopifnot(file.copy(file.path(example, key), directory, recursive = TRUE))
stopifnot(file.copy(file.path(example, "state.json"), directory))
runner <- new_workflow(directory)
runner$hosted_data <- input_source(runner)
body <- cloud_finish_body(runner, directory, root, list(run_id = state$run_id %||% "Run 001"), NULL, list())
size <- function(value) length(charToRaw(json_encode(value)))
total <- size(body)
cat(sprintf(
  "Finish body %d bytes: checkpoint %d, bundle %d, state %d (budget %d, service limit %d)\n",
  total, nchar(body$checkpoint), nchar(body$bundle), size(body$state), budget, service_limit
))
stopifnot(total <= budget)

# The hosted bundle still opens offline and carries everything `make reproduce` checks.
unpacked <- tempfile("payload-bundle-")
dir.create(unpacked)
on.exit(unlink(unpacked, recursive = TRUE), add = TRUE)
archive <- tempfile(fileext = ".zip")
writeBin(cloud_base64(body$bundle), archive)
release_unpack(archive, unpacked)
html <- release_text(file.path(unpacked, "index.html"))
match <- regmatches(html, regexec('<script id="demo-payload" type="application/json">\\s*(.*?)\\s*</script>', html, perl = TRUE))[[1L]]
payload <- jsonlite::fromJSON(gsub("<\\/", "</", match[[2L]], fixed = TRUE), simplifyVector = FALSE)
stopifnot(
  setequal(names(payload$saved$outputs), names(state$records)), is.null(payload$example_pdf_base64),
  grepl('<script src="app/vendor/sql-wasm-inline.js"></script>', html, fixed = TRUE),
  !grepl("__SQLJS__", html, fixed = TRUE), file.exists(file.path(unpacked, "app/vendor/sql-wasm-inline.js")),
  is.character(payload$saved$snapshot_base64), isTRUE(json_read(file.path(unpacked, "INTERFACE.json"))$outputs_linked)
)
for (key in names(state$records)) {
  output <- payload$saved$outputs[[key]]
  stopifnot(
    is.null(output$pdf_base64), identical(output$pdf_href, paste0("reference/", key, "/report.pdf")),
    identical(file_sha256(file.path(unpacked, output$pdf_href)), state$records[[key]]$outputs[["report.pdf"]])
  )
  for (name in names(state$records[[key]]$outputs)) {
    stopifnot(identical(file_sha256(source_path(unpacked, paste0("reference/", key, "/", name))), state$records[[key]]$outputs[[name]]))
  }
}
stopifnot(all(file.exists(file.path(unpacked, c(
  "START-HERE.html", "offline.html", "REPRODUCE.txt", "Makefile",
  "scripts/offline.R", "runtime-catalogue.json", "data/public-source.json", "data/frozen-source.json"
)))))

# The checkpoint restores every recorded file byte for byte.
restored <- tempfile("payload-restored-")
dir.create(restored)
on.exit(unlink(restored, recursive = TRUE), add = TRUE)
cloud_restore(body$checkpoint, restored)
for (key in names(state$records)) {
  for (name in c("record.json", names(state$records[[key]]$outputs))) {
    stopifnot(identical(cloud_bytes(file.path(restored, key, name)), cloud_bytes(file.path(directory, key, name))))
  }
}
cat("Hosted finish payload fixture passed: 22 saved jobs within budget, linked offline page, reference files and checkpoint restore.\n")
