#!/usr/bin/env bash
# Put the fastest Ubuntu mirror first in the runner's apt mirror list.
#
# GitHub's Ubuntu runners download from azure.archive.ubuntu.com, and apt
# moves to the next mirror only when a download fails, not when it is slow.
# When the Azure mirror crawls, installing texlive-full (5 GB) runs past the
# job's timeout. This times a 2 MB download from each candidate and lists
# them fastest first, so the others stay as fallbacks.
set -euo pipefail

list=/etc/apt/apt-mirrors.txt
if [ ! -f "$list" ]; then
  echo "No $list on this runner, so apt keeps its own mirrors."
  exit 0
fi

. /etc/os-release
probe="dists/$VERSION_CODENAME/main/binary-amd64/Packages.gz"

# The runner's current mirrors, the main archive, kernel.org's mirror
# (served from a CDN), and the mirrors Ubuntu lists for the runner's country.
candidates="$(
  {
    grep -o 'http[^[:space:]]*' "$list" || true
    echo http://archive.ubuntu.com/ubuntu/
    echo http://mirrors.edge.kernel.org/ubuntu/
    curl -fsS --max-time 10 http://mirrors.ubuntu.com/mirrors.txt | head -n 8 || true
  } | sed 's:/*$:/:' | awk '!seen[$0]++'
)"

results=""
for mirror in $candidates; do
  speed="$(curl -fsS -o /dev/null --max-time 15 -r 0-1999999 \
    -w '%{speed_download}' "$mirror$probe" 2>/dev/null || echo 0)"
  speed="${speed%%.*}"
  printf '%8s kB/s  %s\n' "$((speed / 1024))" "$mirror"
  results+="$speed $mirror"$'\n'
done

sorted="$(printf '%s' "$results" | sort -rn | awk '$1 > 0 {print $2}')"
if [ -z "$sorted" ]; then
  echo "No mirror answered, so apt keeps its own mirrors."
  exit 0
fi
# apt shuffles mirrors that have no priority, so number them in order.
printf '%s\n' "$sorted" | awk '{print $0 "\tpriority:" NR}' | sudo tee "$list" > /dev/null
echo "apt now uses $(printf '%s\n' "$sorted" | head -n 1) first."
