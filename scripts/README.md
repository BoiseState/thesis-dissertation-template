# Scripts

Run everything from the template folder (the one with `bsu.cls`).

## check.lua - Build and Check

Runs the class's l3build regression tests (`testfiles/`), lints the LaTeX
sources with chktex, builds both templates plus variants with other class
options, fails on any warning in the build logs (including overfull and
underfull boxes), and validates every PDF against PDF/UA-2 with veraPDF. It
runs on Windows, macOS, and Linux, since `texlua` comes with TeX Live.

```
texlua scripts/check.lua
```

Add `--reports` to save a summary and a verbose veraPDF report (HTML) for
each PDF in `build/verapdf`.

- `--no-verapdf` skips veraPDF.
- `--package` also builds `build/bsu-thesis-template.zip`, the student ZIP
  that releases publish (named `bsu-thesis-template-<release>.zip` when
  `RELEASE_TAG` is set).
- Set `VERAPDF` to use a veraPDF that is not on your PATH, such as
  `VERAPDF="docker run --rm -v \"$PWD\":/work -w /work verapdf/cli:v1.30.4"`.

The variants and the ZIP go in `build/`. `make check`, the pre-push hook,
and CI all run this script.

## release.lua - Cut a Release

Names the release for today's date (`2026.12.03`, or `2026.12.03.2` for a
second release that day), puts the date in the `\ProvidesClass` line of
`bsu.cls`, runs the full check, then commits, tags, and pushes. Pushing
the tag starts the release workflow, which publishes the GitHub Release.

```
texlua scripts/release.lua --dry-run
texlua scripts/release.lua
```

Run it on an up to date default branch with no changes. `--dry-run` shows
the tag and every command without changing anything.

## install/ - Set Up a Computer

Each script installs TeX Live 2025 or later, latexmk, VS Code, and the
LaTeX Workshop extension, skipping anything already installed. It then
builds the template once to make sure everything works.

| Script | Platform | Run |
|---|---|---|
| `windows.ps1` | Windows 10 or 11 | `powershell -ExecutionPolicy Bypass -File scripts\install\windows.ps1` |
| `mac.sh` | macOS | `bash scripts/install/mac.sh` |
| `ubuntu.sh` | Ubuntu or Debian | `bash scripts/install/ubuntu.sh` |
| `fedora.sh` | Fedora | `bash scripts/install/fedora.sh` |

Options (PowerShell names in parentheses):

- `--verapdf` (`-VeraPDF`) also installs veraPDF to check PDFs.
- `--no-editor` (`-NoEditor`) skips VS Code and LaTeX Workshop.
- `--no-build` (`-NoBuild`) skips the test build.

How each one gets TeX Live:

- **Windows** runs the TeX Live installer from tug.org.
- **macOS** installs MacTeX with Homebrew, and installs Homebrew first if it
  is missing.
- **Ubuntu and Fedora** use the distribution's TeX Live when it is 2025 or
  later. Otherwise they install TeX Live from tug.org into
  `/usr/local/texlive` and link it into `/usr/local/bin`.

`common.sh` holds the helpers the three bash scripts share and is not run
on its own. The `install-scripts` CI workflow runs every script on a fresh
machine whenever one changes.

The step-by-step guides in [docs](../docs) explain the scripts for
students, along with how to do the same steps by hand.
