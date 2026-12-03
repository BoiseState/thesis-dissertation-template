#!/usr/bin/env bash
# Fail if a LaTeX log shows a problem that still produces a PDF: undefined
# references or citations, missing characters, or tagging warnings that
# would leave the PDF less accessible.
set -euo pipefail

status=0
for log in "$@"; do
  if grep -E -n \
      -e 'LaTeX Warning: (Reference|Citation).*undefined' \
      -e 'There were undefined references' \
      -e 'Missing character' \
      -e 'Package tagpdf Warning' \
      -e 'Package (tag|ltx) (Warning|Error)' \
      "$log"; then
    echo "check-logs: problems in $log" >&2
    status=1
  fi
done
exit "$status"
