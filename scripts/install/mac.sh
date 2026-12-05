#!/usr/bin/env bash
# Set up a Mac to write a thesis with this template: Homebrew, MacTeX,
# VS Code with LaTeX Workshop, and optionally veraPDF.
#
#   bash scripts/install/mac.sh [--no-editor] [--verapdf] [--no-build]

source "$(dirname "$0")/common.sh"
parse_args "$@"

# MacTeX puts its programs here and adds it to the PATH of new terminals.
export PATH="/Library/TeX/texbin:$PATH"

if ! command -v brew > /dev/null 2>&1; then
  say "Installing Homebrew (it will ask for your password)"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# Homebrew lives in /opt/homebrew on Apple silicon and /usr/local on Intel.
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [ -x "$b" ] && eval "$("$b" shellenv)" && break
done

if tl_is_current; then
  say "TeX Live $(tl_year) is already installed"
else
  say "Installing MacTeX (about 6 GB, this takes a while)"
  brew install --cask mactex-no-gui
  eval "$(/usr/libexec/path_helper)"
  export PATH="/Library/TeX/texbin:$PATH"
  hash -r
fi

if [ "$editor" -eq 1 ]; then
  if [ -d "/Applications/Visual Studio Code.app" ] || command -v code > /dev/null 2>&1; then
    say "VS Code is already installed"
  else
    say "Installing VS Code"
    brew install --cask visual-studio-code
  fi
  export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
  install_latex_workshop
fi

if [ "$verapdf" -eq 1 ]; then
  say "Installing veraPDF"
  brew install verapdf
fi

finish
