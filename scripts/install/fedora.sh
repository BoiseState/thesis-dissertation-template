#!/usr/bin/env bash
# Set up Fedora to write a thesis with this template: TeX Live, latexmk,
# VS Code with LaTeX Workshop, and optionally veraPDF.
#
#   bash scripts/install/fedora.sh [--no-editor] [--verapdf] [--no-build]
#
# Uses Fedora's TeX Live when it is 2025 or later and installs TeX Live
# from tug.org otherwise.

source "$(dirname "$0")/common.sh"
parse_args "$@"

say "Installing the tools this script needs"
$SUDO dnf install -y curl perl tar unzip findutils

if tl_is_current; then
  say "TeX Live $(tl_year) is already installed"
else
  # Fedora versions TeX Live by release date, such as 20250308.
  dnf_year="$(dnf repoquery --latest-limit 1 --qf '%{version}\n' texlive-base 2>/dev/null | head -n 1 | cut -c 1-4)"
  case "$dnf_year" in [0-9][0-9][0-9][0-9]) ;; *) dnf_year=0 ;; esac
  if [ "$dnf_year" -ge "$MIN_TL_YEAR" ]; then
    say "Installing TeX Live $dnf_year from dnf (about 6 GB)"
    $SUDO dnf install -y texlive-scheme-full latexmk
  else
    echo "dnf only has TeX Live $dnf_year, which is too old."
    install_texlive_upstream
  fi
fi

if [ "$editor" -eq 1 ]; then
  if command -v code > /dev/null 2>&1; then
    say "VS Code is already installed"
  else
    # Microsoft's repository, as in the VS Code setup guide for Linux.
    say "Installing VS Code"
    $SUDO rpm --import https://packages.microsoft.com/keys/microsoft.asc
    printf '%s\n' '[code]' 'name=Visual Studio Code' \
      'baseurl=https://packages.microsoft.com/yumrepos/vscode' \
      'enabled=1' 'gpgcheck=1' \
      'gpgkey=https://packages.microsoft.com/keys/microsoft.asc' |
      $SUDO tee /etc/yum.repos.d/vscode.repo > /dev/null
    $SUDO dnf install -y code
  fi
  install_latex_workshop
fi

if [ "$verapdf" -eq 1 ]; then
  $SUDO dnf install -y java-latest-openjdk-headless
  install_verapdf_izpack
fi

finish
