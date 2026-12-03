#!/usr/bin/env bash
# Validate PDFs against PDF/UA-2 with veraPDF. Set VERAPDF to another
# command, such as a docker run line, to use a veraPDF that is not on PATH.
set -euo pipefail

verapdf="${VERAPDF:-verapdf}"
status=0
for pdf in "$@"; do
  # veraPDF prints "PASS <file> ua2" or "FAIL <file> ua2" followed by the
  # failed rules.
  out="$($verapdf --flavour ua2 --format text --verbose "$pdf" 2>&1)" || true
  if printf '%s\n' "$out" | grep -q '^PASS '; then
    echo "PDF/UA-2 pass: $pdf"
  else
    printf '%s\n' "$out" >&2
    echo "PDF/UA-2 fail: $pdf" >&2
    status=1
  fi
done
exit "$status"
