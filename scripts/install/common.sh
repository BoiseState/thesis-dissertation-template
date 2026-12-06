# Shared helpers for mac.sh, ubuntu.sh, and fedora.sh. Not run directly.

set -euo pipefail

# The class needs TeX Live 2025 or later to build a tagged PDF.
MIN_TL_YEAR=2025
# The veraPDF version CI uses (the verapdf/cli Docker tag in the workflows).
VERAPDF_VERSION=1.30.4

# CTAN mirrors to get TeX Live from. mirror.ctan.org sends each request to a
# mirror near you, but now and then that mirror answers with an error or a
# bot-check page instead of the file. So try it a few times, then try some
# big mirrors by name.
CTAN_MIRRORS="https://mirror.ctan.org https://mirror.ctan.org https://mirror.ctan.org
  https://mirrors.mit.edu/CTAN https://mirrors.rit.edu/CTAN
  https://ctan.math.illinois.edu https://mirror.math.princeton.edu/pub/CTAN"

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$here/../.." && pwd)"

editor=1
verapdf=0
build=1

usage() {
  cat <<EOF
Usage: $0 [--no-editor] [--verapdf] [--no-build]

Installs TeX Live $MIN_TL_YEAR or later and latexmk, then VS Code with the
LaTeX Workshop extension, then builds the template to make sure it works.

  --no-editor  skip VS Code and LaTeX Workshop
  --verapdf    also install veraPDF to check PDFs for accessibility
  --no-build   skip the test build at the end
EOF
}

parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --no-editor) editor=0 ;;
      --verapdf) verapdf=1 ;;
      --no-build) build=0 ;;
      -h | --help) usage; exit 0 ;;
      *) usage >&2; exit 2 ;;
    esac
    shift
  done
}

say() {
  printf '\n==> %s\n' "$*"
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

# Run as root without sudo (in a container, say) or with sudo otherwise.
if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

# Download a URL to a file, trying again if the network or server fails.
fetch() {
  local url="$1" out="$2" try
  for try in 1 2 3 4; do
    curl -fsSL --connect-timeout 20 -o "$out" "$url" && return 0
    echo "Downloading $url failed (try $try of 4)."
    [ "$try" -lt 4 ] && sleep $((try * 10))
  done
  return 1
}

# Year of the TeX Live that lualatex comes from, or 0 if there is none.
tl_year() {
  local line
  line="$(lualatex --version 2>/dev/null | head -n 1)" || true
  case "$line" in
    *"TeX Live "[0-9][0-9][0-9][0-9]*)
      printf '%s\n' "$line" | sed 's/.*TeX Live \([0-9][0-9][0-9][0-9]\).*/\1/'
      ;;
    *) echo 0 ;;
  esac
}

tl_is_current() {
  [ "$(tl_year)" -ge "$MIN_TL_YEAR" ]
}

# Install the full TeX Live from upstream into /usr/local/texlive and link
# its programs into /usr/local/bin. Used when the distribution's TeX Live
# is too old.
install_texlive_upstream() {
  say "Installing TeX Live from tug.org (about 8 GB, this takes a while)"
  local work mirror url tlnet=""
  work="$(mktemp -d)"
  # Keep the first mirror that sends a real archive, and have install-tl get
  # the packages from that same mirror instead of a new random one.
  for mirror in $CTAN_MIRRORS; do
    if url="$(curl -fsSL --connect-timeout 20 -w '%{url_effective}' \
        -o "$work/install-tl.tar.gz" \
        "$mirror/systems/texlive/tlnet/install-tl-unx.tar.gz")" &&
      tar -tzf "$work/install-tl.tar.gz" > /dev/null 2>&1; then
      tlnet="${url%/install-tl-unx.tar.gz}"
      break
    fi
    echo "Could not get the TeX Live installer from $mirror, trying another mirror."
  done
  [ -n "$tlnet" ] || die "no CTAN mirror would send the TeX Live installer"
  echo "Installing from $tlnet"
  tar -xzf "$work/install-tl.tar.gz" -C "$work"
  (cd "$work"/install-tl-2* &&
    $SUDO perl ./install-tl --no-interaction --scheme=full --paper=letter \
      --repository "$tlnet")
  local tlmgr
  tlmgr="$(ls -d /usr/local/texlive/20*/bin/*/tlmgr | sort | tail -n 1)"
  $SUDO "$tlmgr" path add
  rm -rf "$work"
  hash -r
}

# Install the veraPDF GUI and command line into ~/verapdf with its own
# installer, and link the command into ~/.local/bin. Needs Java.
install_verapdf_izpack() {
  say "Installing veraPDF into $HOME/verapdf"
  local work dest="$HOME/verapdf"
  work="$(mktemp -d)"
  fetch "https://software.verapdf.org/releases/${VERAPDF_VERSION%.*}/verapdf-greenfield-$VERAPDF_VERSION-installer.zip" \
    "$work/verapdf.zip" || die "could not download veraPDF"
  (cd "$work" && unzip -q verapdf.zip)
  cat > "$work/auto-install.xml" <<EOF
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<AutomatedInstallation langpack="eng">
  <com.izforge.izpack.panels.htmlhello.HTMLHelloPanel id="welcome"/>
  <com.izforge.izpack.panels.target.TargetPanel id="install_dir">
    <installpath>$dest</installpath>
  </com.izforge.izpack.panels.target.TargetPanel>
  <com.izforge.izpack.panels.packs.PacksPanel id="sdk_pack_select">
    <pack index="0" name="veraPDF GUI" selected="true"/>
    <pack index="1" name="veraPDF CLI" selected="true"/>
    <pack index="2" name="veraPDF Documentation" selected="false"/>
    <pack index="3" name="veraPDF Sample Plugins" selected="false"/>
  </com.izforge.izpack.panels.packs.PacksPanel>
  <com.izforge.izpack.panels.install.InstallPanel id="install"/>
  <com.izforge.izpack.panels.finish.FinishPanel id="finish"/>
</AutomatedInstallation>
EOF
  java -jar "$work"/verapdf-greenfield-*/verapdf-izpack-installer-*.jar \
    "$work/auto-install.xml"
  mkdir -p "$HOME/.local/bin"
  ln -sf "$dest/verapdf" "$HOME/.local/bin/verapdf"
  ln -sf "$dest/verapdf-gui" "$HOME/.local/bin/verapdf-gui"
  rm -rf "$work"
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH"
       echo "Add $HOME/.local/bin to your PATH to run verapdf from a new terminal." ;;
  esac
}

install_latex_workshop() {
  if command -v code > /dev/null 2>&1; then
    say "Installing the LaTeX Workshop extension for VS Code"
    code --install-extension James-Yu.latex-workshop --force
  else
    echo "VS Code is not on your PATH, so install the LaTeX Workshop extension from its Extensions view."
  fi
}

# Build the template once. This also builds the font cache, which makes the
# first build slow, so it is better done now than when you are writing.
test_build() {
  say "Building the template to make sure everything works"
  (cd "$repo" &&
    latexmk -interaction=nonstopmode -halt-on-error \
      bsu-thesis-dissertation-template.tex > /dev/null) ||
    die "the test build failed, see bsu-thesis-dissertation-template.log"
  echo "Built $repo/bsu-thesis-dissertation-template.pdf"
}

finish() {
  tl_is_current || die "lualatex is still older than TeX Live $MIN_TL_YEAR"
  [ "$build" -eq 1 ] && test_build
  say "Done. $(lualatex --version | head -n 1)"
  echo "Open a new terminal so it picks up the new PATH."
}
