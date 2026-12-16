# Using the Template on a Mac

These steps get the template, set up your Mac, and build your first PDF.
Plan on about 30 minutes, most of it waiting for the download.

## 1. Get the Template

Download the `bsu-thesis-template` ZIP (named for the release, like
`bsu-thesis-template-2026.12.14.zip`) from the newest release on the
template's GitHub page. It has just the files you need and the sample PDFs.
If there is no release yet, use **Code > Download ZIP** instead. Unzip it,
or clone the repository with git so you can pull in fixes later:

```
git clone https://github.com/BoiseState/thesis-dissertation-template.git thesis
cd thesis
```

Keep `bsu.cls`, `bsu-chicago.bst`, `latexmkrc`, and `references.bib` in
the same folder as your `.tex` file.

## 2. Set Up Your Mac

You can run the setup script (Option A) or do the same steps yourself
(Option B). Both end up in the same place.

### Option A: Run the Setup Script

The script installs Homebrew, MacTeX, VS Code, and the LaTeX Workshop
extension, skipping anything you already have, then builds the template to
make sure everything works. Open Terminal in the template folder (drag the
folder onto the Terminal icon in the Dock) and run:

```
bash scripts/install/mac.sh
```

It asks for your password to install Homebrew and MacTeX. Add `--verapdf`
to also install veraPDF for checking accessibility, or `--no-editor` to skip
VS Code. When it finishes, open a new Terminal window so it picks up the new
PATH, then skip to step 3.

### Option B: Set Up by Hand

#### Install TeX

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

#### Pick an Editor

- **TeXShop** comes with MacTeX. The templates start with
  `% !TEX TS-program = lualatex`, so TeXShop picks LuaLaTeX on its own. Run
  **Typeset > BibTeX** once after you add citations, then typeset again.
- [Visual Studio Code](https://code.visualstudio.com) with the [LaTeX
  Workshop](https://marketplace.visualstudio.com/items?itemName=James-Yu.latex-workshop)
  extension. Open the template folder in VS Code and it offers to install
  the extension. The folder's `.vscode` settings make it build with
  latexmk, which handles BibTeX for you, every time you save. See [Writing in VS Code](vscode.md).

## 3. Build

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

## 4. Check Accessibility (Optional)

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
