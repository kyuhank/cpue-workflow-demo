#!/bin/sh
# Batch job: reproduce the 1.19.0 offline archive in process mode inside the declared image.
set -u
here=$(pwd)
mkdir -p out
export PAPER_RUNTIME=process
export PAPER_RUNTIME_DECLARED_IMAGE="$DECLARED_IMAGE"
export R_LIBS_USER="$here/hostlib"
{
  echo "started: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "host: $(hostname)"  # removed from the published copies
  echo "cpus: $(nproc)"
  echo "job_ad_image: $(grep -E '^(DockerImage|ContainerImage) *=' "${_CONDOR_JOB_AD:-/nonexistent}" 2>/dev/null | head -1)"
  R --version | head -1
  quarto --version
  echo "make: $(command -v make || echo absent)"
  echo "archive: $ARCHIVE_SHA256"
} > out/job-info.txt 2>&1
start=$(date +%s)
cd archive
if command -v make >/dev/null; then make reproduce; else Rscript --vanilla scripts/offline.R reproduce; fi > "$here/out/reproduce.txt" 2>&1
status=$?
cd "$here"
echo "reproduce_exit: $status" >> out/job-info.txt
echo "reproduce_seconds: $(( $(date +%s) - start ))" >> out/job-info.txt
echo "finished: $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> out/job-info.txt
tail -3 out/reproduce.txt >> out/job-info.txt
tar czf result.tar.gz out
[ "$status" -eq 0 ]
