# Using the Template on Linux

These steps get the template, set up your computer, and build your first
PDF.

## 1. Get the Template

Download the `bsu-thesis-template` ZIP (named for the release, like
`bsu-thesis-template-2026.12.14.zip`) from the newest release on the
template's GitHub page. It has just the files you need and the sample PDFs.
If there is no release yet, use **Code > Download ZIP** instead. Or clone
the repository so you can pull in fixes later:

```
git clone https://github.com/BoiseState/thesis-dissertation-template.git thesis
cd thesis
```

Keep `bsu.cls`, `bsu-chicago.bst`, `latexmkrc`, and `references.bib` in
the same folder as your `.tex` file.

## 2. Set Up Your Computer

You can run the setup script for your distribution (Option A) or do the
same steps yourself (Option B). Both end up in the same place.

### Option A: Run the Setup Script

The scripts install TeX Live, latexmk, VS Code, and the LaTeX Workshop
extension, skipping anything you already have, then build the template to
make sure everything works. If your distribution's TeX Live is older than
2025, they install the current TeX Live from tug.org instead. In the
template folder, run the one for your distribution:

```
# Ubuntu or Debian
bash scripts/install/ubuntu.sh

# Fedora
bash scripts/install/fedora.sh
```

They use `sudo`, so they ask for your password. Add `--verapdf` to also
install veraPDF for checking accessibility, or `--no-editor` to skip VS
Code. When it finishes, open a new terminal so it picks up the new PATH,
then skip to step 3. On other distributions, use Option B.

### Option B: Set Up by Hand

#### Install TeX Live

The class needs TeX Live 2025 or later, because older versions cannot build
the tagged PDF that the accessibility rules require. Distribution packages
often lag a year or more behind, so check the version before you rely on
them.

First try your package manager:

```
# Debian or Ubuntu
sudo apt install texlive-full latexmk

# Fedora
sudo dnf install texlive-scheme-full latexmk

# Arch
sudo pacman -S texlive
```

Then check the version:

```
lualatex --version
```

If the first line says `TeX Live 2024` or older, remove the distribution
packages and install TeX Live from upstream instead. It installs into
`/usr/local/texlive` and does not touch your system packages:

```
cd /tmp
curl -LO https://mirror.ctan.org/systems/texlive/tlnet/install-tl-unx.tar.gz
tar xzf install-tl-unx.tar.gz
cd install-tl-2*
sudo perl ./install-tl --no-interaction --paper=letter
```

Then put its programs on your `PATH` and open a new terminal:

```
sudo "$(ls -d /usr/local/texlive/20*/bin/*/tlmgr | sort | tail -n 1)" path add
```

That links them into `/usr/local/bin`, the same way the setup script does.
The [TeX Live quick install
guide](https://tug.org/texlive/quickinstall.html) has more detail.

#### Pick an Editor

Any editor works, since `make` does the build. [Visual Studio
Code](https://code.visualstudio.com) with the LaTeX Workshop extension,
[TeXstudio](https://www.texstudio.org), Kile, Emacs with AUCTeX, and Vim
with VimTeX all work well. Open the template folder in VS Code and it
offers to install LaTeX Workshop, and the folder's `.vscode` settings make
it build with latexmk. See [Writing in VS Code](vscode.md). In TeXstudio or Kile, set the build to
**Latexmk** so it reads `latexmkrc`.

## 3. Build

```
make
```

That runs `latexmk`, which uses LuaLaTeX and runs BibTeX as needed. The
first build takes a minute while LuaLaTeX caches its fonts, and later builds
are faster.

If you see `Missing \DocumentMetadata`, the first line of your `.tex` file
was removed. Put it back, it is what makes the PDF accessible.

## 4. Check Accessibility (Optional)

The template is set up to pass PDF/UA-2, but your own figures and tables
need alt text and header rows (see the template's Figures and Tables
chapters). To check your PDF the same way CI does, install
[veraPDF](https://verapdf.org/software/) (it needs Java 11 or later), make
sure `verapdf` is on your `PATH`, and run:

```
make check
```

If you have Docker, you can skip the install and use the same image CI
uses:

```
VERAPDF="docker run --rm -v \"$PWD\":/work -w /work verapdf/cli:v1.30.4" make check
```

## Getting Help

For formatting questions, email the primary maintainer listed in the [README](../README.md#contributors).
