# Using the Template on Linux

These steps install TeX Live, get the template, and build your first PDF.

## 1. Install TeX Live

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
sudo perl ./install-tl --no-interaction
```

Then add it to your `PATH` in `~/.bashrc` or `~/.zshrc` (use `aarch64-linux`
instead of `x86_64-linux` on ARM), and open a new terminal:

```
export PATH="/usr/local/texlive/$(date +%Y)/bin/x86_64-linux:$PATH"
```

If the installer made a directory for a different year, use that year in
place of `$(date +%Y)`. The [TeX Live quick install
guide](https://tug.org/texlive/quickinstall.html) has more detail.

## 2. Get the Template

Download `bsu-thesis-template.zip` from the newest release on the
template's GitHub page. It has just the files you need and the sample PDFs.
If there is no release yet, use **Code > Download ZIP** instead. Or clone
the repository so you can pull in fixes later:

```
git clone <repository URL> thesis
cd thesis
```

Keep `bsu-cs.cls`, `latexmkrc`, and `references.bib` in the same folder as
your `.tex` file.

## 3. Pick an Editor

Any editor works, since `make` does the build. [Visual Studio
Code](https://code.visualstudio.com) with the LaTeX Workshop extension,
[TeXstudio](https://www.texstudio.org), Kile, Emacs with AUCTeX, and Vim
with VimTeX all work well. In TeXstudio or Kile, set the build to
**Latexmk** so it reads `latexmkrc`.

## 4. Build

```
make
```

That runs `latexmk`, which uses LuaLaTeX and runs BibTeX as needed. The
first build takes a minute while LuaLaTeX caches its fonts, and later builds
are faster.

If you see `Missing \DocumentMetadata`, the first line of your `.tex` file
was removed. Put it back, it is what makes the PDF accessible.

## 5. Check Accessibility (Optional)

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
VERAPDF="docker run --rm -v $PWD:/work -w /work verapdf/cli:v1.30.4" make check
```

## Getting Help

For formatting questions, email the primary maintainer listed in the [README](../README.md#contributors).
