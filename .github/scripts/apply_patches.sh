#!/usr/bin/env bash
# Applies every patches/*.patch (sorted) to the working tree.
# Idempotent: a patch that is already applied is skipped.
# Exit codes: 0 = ok (changed or nothing to do), 1 = a patch does not apply.
set -euo pipefail

shopt -s nullglob
patches=(patches/*.patch)

if [ ${#patches[@]} -eq 0 ]; then
  echo "No patches found in patches/ - nothing to do."
  exit 0
fi

for p in "${patches[@]}"; do
  echo "==> $p"
  if git apply --reverse --check "$p" 2>/dev/null; then
    echo "    already applied - skipping"
    continue
  fi
  if ! git apply --check --verbose "$p"; then
    echo "::error file=$p::Patch does not apply cleanly to the current tree"
    exit 1
  fi
  git apply --verbose "$p"
  echo "    applied"
done
