# Using the Template on a Mac

These steps install TeX, get the template, and build your first PDF. Plan on
about 30 minutes, most of it waiting for the download.

## 1. Install TeX

The class needs TeX Live 2025 or later, because older versions cannot build
the tagged PDF that the accessibility rules require.

Install [MacTeX](https://tug.org/mactex/), the Mac version of TeX Live. It
is about 6 GB and includes LuaLaTeX, latexmk, BibTeX, and the TeXShop
editor. If you use Homebrew, this does the same thing without the GUI apps:

```
brew install --cask mactex-no-gui
```

Open a new Terminal window and make sure it worked:

```
lualatex --version
latexmk --version
```

The first line of the `lualatex` output should say `TeX Live 2025` or later.
If you installed MacTeX a while ago, update it with **TeX Live Utility** or
`sudo tlmgr update --self --all`.

## 2. Get the Template

Download `bsu-thesis-template.zip` from the newest release on the
template's GitHub page. It has just the files you need and the sample PDFs.
If there is no release yet, use **Code > Download ZIP** instead. Unzip it,
or clone the repository with git so you can pull in fixes later:

```
git clone <repository URL> thesis
cd thesis
```

Keep `bsu-cs.cls`, `latexmkrc`, and `references.bib` in the same folder as
your `.tex` file.

## 3. Pick an Editor

- **TeXShop** comes with MacTeX. The templates start with
  `% !TEX TS-program = lualatex`, so TeXShop picks LuaLaTeX on its own. Run
  **Typeset > BibTeX** once after you add citations, then typeset again.
- [Visual Studio Code](https://code.visualstudio.com) with the [LaTeX
  Workshop](https://marketplace.visualstudio.com/items?itemName=James-Yu.latex-workshop)
  extension builds with latexmk by default, which handles BibTeX for you.

## 4. Build

In Terminal, in the template folder:

```
make
```

That runs `latexmk`, which uses LuaLaTeX and runs BibTeX as needed. The
first build takes a minute while LuaLaTeX caches its fonts, and later builds
are faster. If `make` is missing, run `xcode-select --install` or just run
`latexmk bsu-thesis-dissertation-template.tex`.

If you see `Missing \DocumentMetadata`, the first line of your `.tex` file
was removed. Put it back, it is what makes the PDF accessible.

## 5. Check Accessibility (Optional)

The template is set up to pass PDF/UA-2, but your own figures and tables
need alt text and header rows (see the template's Figures and Tables
chapters). To check your PDF the same way CI does:

```
brew install verapdf
make check
```

`make check` builds the templates, looks for warnings in the logs, and
validates the PDFs. To check your own file, run
`verapdf --flavour ua2 --format text yourfile.pdf`.

## Getting Help

For formatting questions, email the primary maintainer listed in the [README](../README.md#contributors).
