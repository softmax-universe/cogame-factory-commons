#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$#" -ne 1 ]]; then
  echo "usage: $0 /absolute/path/to/static-replay-viewer" >&2
  exit 1
fi

requested_output="$1"

if [[ "${requested_output}" != /* || "$(basename "${requested_output}")" != "static-replay-viewer" ]]; then
  echo "unsafe bundle output: ${requested_output}" >&2
  exit 1
fi

# `mkdir -p` the parent BEFORE resolving it: paintbot's hook resolves its
# output path by cd-ing into the parent, which `coworld build` pre-creates but
# a fresh CI checkout does not — so the unfixed hook exits 1 in ci.yml while
# working locally (ecos, 2026-08-23). Every fork of this hook inherits the bug.
mkdir -p "$(dirname "${requested_output}")"
output_parent="$(cd "$(dirname "${requested_output}")" && pwd -P)"
output_dir="${output_parent}/static-replay-viewer"
if [[ "${output_dir}" != "${repo_dir}"/* || -L "${output_dir}" ]]; then
  echo "unsafe bundle output: ${requested_output}" >&2
  exit 1
fi

rm -rf "${output_dir}"
mkdir -p "${output_dir}"

# The local exporter writes only the files from the scratch output stage.
build=(docker build)
if docker buildx version >/dev/null 2>&1; then
  build=(docker buildx build)
fi
DOCKER_BUILDKIT=1 "${build[@]}" --platform linux/amd64 \
  --file "${repo_dir}/Dockerfile.replay-viewer" --target static-replay-viewer \
  --output "type=local,dest=${output_dir}" "${repo_dir}"

test -f "${output_dir}/index.html"
