#!/usr/bin/env bash
# Set up Ubuntu (or Debian) to write a thesis with this template: TeX Live,
# latexmk, VS Code with LaTeX Workshop, and optionally veraPDF.
#
#   bash scripts/install/ubuntu.sh [--no-editor] [--verapdf] [--no-build]
#
# Uses the distribution's TeX Live when it is 2025 or later and installs
# TeX Live from tug.org otherwise.

source "$(dirname "$0")/common.sh"
parse_args "$@"

say "Installing the tools this script needs"
$SUDO apt-get update
$SUDO apt-get install -y curl perl tar unzip

if tl_is_current; then
  say "TeX Live $(tl_year) is already installed"
else
  # The candidate version looks like 2023.20240207-1.
  apt_year="$(apt-cache policy texlive-base | awk '/Candidate:/ {print substr($2, 1, 4)}')"
  case "$apt_year" in [0-9][0-9][0-9][0-9]) ;; *) apt_year=0 ;; esac
  if [ "$apt_year" -ge "$MIN_TL_YEAR" ]; then
    say "Installing TeX Live $apt_year from apt (about 6 GB)"
    $SUDO apt-get install -y texlive-full latexmk
  else
    echo "apt only has TeX Live $apt_year, which is too old."
    install_texlive_upstream
  fi
fi

if [ "$editor" -eq 1 ]; then
  if command -v code > /dev/null 2>&1; then
    say "VS Code is already installed"
  elif command -v snap > /dev/null 2>&1; then
    say "Installing VS Code"
    $SUDO snap install code --classic
  else
    echo "Install VS Code from https://code.visualstudio.com, then run this script again."
  fi
  install_latex_workshop
fi

if [ "$verapdf" -eq 1 ]; then
  $SUDO apt-get install -y default-jre
  install_verapdf_izpack
fi

finish
