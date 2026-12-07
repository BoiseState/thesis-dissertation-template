# Boise State Thesis and Dissertation Template

[![check](../../actions/workflows/check.yml/badge.svg)](../../actions/workflows/check.yml)
[![install-scripts](../../actions/workflows/install-scripts.yml/badge.svg)](../../actions/workflows/install-scripts.yml)
[![release](../../actions/workflows/release.yml/badge.svg)](../../actions/workflows/release.yml)

LaTeX class and templates for a Boise State thesis, dissertation, project
report, or proposal. The class sets the Graduate College's margins,
spacing, page numbers, and front pages, can match its Word template
(`docs/Boise State Dissertation and Thesis Template.dotm`), and builds a
tagged PDF that passes PDF/UA-2, the accessibility standard for PDFs that
Section 508 and the ADA Title II rule rely on.

> [!TIP]
> ### [Start here: boisestate.github.io/thesis-dissertation-template](https://boisestate.github.io/thesis-dissertation-template/)
>
> The project site has the setup guides for Windows, Mac, Linux, and
> Overleaf, plus one-click downloads of the template and the sample PDFs.

> [!NOTE]
> Writing in Word instead? The Graduate College hosts the official Word
> template on its
> [Template and Formatting page](https://www.boisestate.edu/graduatecollege-success/thesis-and-dissertation/template-and-formatting/).

## Samples

From the latest release:

- [Thesis and dissertation sample (PDF)](../../releases/latest/download/bsu-thesis-dissertation-template.pdf)
- [Proposal sample (PDF)](../../releases/latest/download/bsu-proposal.pdf)
- [Student download (ZIP)](../../releases/latest/download/bsu-thesis-template.zip): the files you need
  to write, the setup guides, and the setup scripts
- [Accessibility results](https://boisestate.github.io/thesis-dissertation-template/accessibility.html):
  whether each sample meets PDF/UA-2, in plain words, with veraPDF's
  reports for each one

These links always point at the newest release of whichever repository
you are viewing, so they stay current without editing this file.

## Files

- `bsu-thesis-dissertation-template.tex` - Start here for a thesis,
  dissertation, or project report. It also explains the formatting rules.
- `bsu-proposal.tex` - Start here for a proposal.
- `bsu-cs.cls` - The class. Keep it in the same folder as your `.tex` file.
- `references.bib` - Example bibliography.
- `bsu-chicago.bst` - Author-date reference style that matches the Word
  template.
- `latexmkrc` - Tells `latexmk` and Overleaf to build with LuaLaTeX.
- `scripts/check.lua` - Builds and checks everything (see Checking).

## Getting Started

Step-by-step setup for [Windows](docs/windows.md), [Mac](docs/mac.md),
[Linux](docs/linux.md), and [Overleaf](docs/overleaf.md). The same guides
are on the [project site](https://boisestate.github.io/thesis-dissertation-template/).

Setup scripts in `scripts/install/` install TeX Live, VS Code, and LaTeX
Workshop on Windows (`windows.ps1`), macOS (`mac.sh`), Ubuntu or Debian
(`ubuntu.sh`), and Fedora (`fedora.sh`). The guides explain how to run them
or do the same steps by hand. CI tests each script on a fresh machine
whenever the scripts change.

## Building

The class needs LuaLaTeX and a TeX Live from 2025 or later, because older
versions cannot tag the PDF. Each guide covers installing it and building
on that platform:

- [Windows](docs/windows.md#3-build): `latexmk bsu-thesis-dissertation-template.tex`
- [Mac](docs/mac.md#3-build) and [Linux](docs/linux.md#3-build): `make`
- [Overleaf](docs/overleaf.md#2-set-the-compiler): set Menu > Compiler to
  LuaLaTeX, then Recompile

## Class Options

```latex
\documentclass[thesis]{bsu-cs}           % default
\documentclass[dissertation]{bsu-cs}
\documentclass[project]{bsu-cs}          % project report
\documentclass[thesis,proposal]{bsu-cs}  % proposal
```

Add `oneside` for a 1.5 inch left margin on every page instead of mirrored
margins.

The default look is the classic one: Computer Modern (Latin Modern),
numbered bold headings, chapters headed "CHAPTER 1" with the title on the
next line, blue entries in the table of contents and lists, captions like
"Figure 2.1: Title", numbered citations, and code on a gray background.
Add `wordtemplate` to match the Graduate College's Word template instead:
Times, unnumbered headings, "CHAPTER ONE: TITLE", and author-date
citations. Both are just as accessible. The Graduate College reviews your
format against the Word template, so check with your program about which
one to use.
Any other option stops the build with an error, so a typo is caught.

## Keeping It Accessible

The class handles headings, bookmarks, the table of contents, page numbers,
and PDF tagging. You still need to:

- Give every image alt text with `\includegraphics[alt={...}]{file}`. The
  build stops if you forget. Use `artifact` instead of `alt` for purely
  decorative images.
- Give every table a header row. The templates mark the first row as the
  header with `\tagpdfsetup{table/header-rows={1}}`.
- Put code in a `code` environment, which makes a captioned figure:
  `\begin{code}{Caption}` ... `\end{code}`. The `listings` and `minted`
  packages break tagging.
- Check a package on the [tagging status
  list](https://latex3.github.io/tagging-project/tagging-status/) before you
  add it. Some common ones (caption, listings, titlesec, tocloft, float,
  subcaption, multirow) currently break tagging.

More reading:

- [Creating accessible PDFs on Overleaf](https://docs.overleaf.com/writing-and-editing/creating-accessible-pdfs)
- [Accessible mathematical content in PDF](https://pdfa.org/event/webinar-accessible-mathematical-content-in-pdf/)

## Checking

```
texlua scripts/check.lua
```

This runs the class's regression tests with l3build, lints the LaTeX sources
with chktex, builds both templates plus variants with other class options,
fails on any warning in the build logs (including overfull and underfull
boxes), and validates every PDF against PDF/UA-2 with
[veraPDF](https://verapdf.org). It runs on Windows, macOS, and Linux, since
`texlua` comes with TeX Live. `make check` runs the same thing. Install
veraPDF first (`brew install verapdf` on a Mac), or add `--no-verapdf` to
skip it.

The pre-push hook runs the check. Turn it on once per clone:

```
git config core.hooksPath .githooks
```

CI runs the check on Linux, macOS, and Windows for every push and pull
request, and every Monday to catch TeX Live updates, plus once on TeX Live
2025, the oldest version supported. Linux and macOS validate every PDF with
veraPDF. Windows runners have no veraPDF, so
Windows only builds and checks the logs.

Each check run's summary page shows a table of the veraPDF results and
links a download of two HTML reports per PDF: a summary (pass or fail,
counts, and any failed rules) and a verbose report (every rule, passed or
failed). Run `texlua scripts/check.lua --reports` to write the same reports
to `build/verapdf`, along with `build/accessibility-report.pdf` and
`build/accessibility-summary.md`, the plain-language versions for people who
are not PDF experts.

## Releases

Releases are named by date, like `2026.12.03`. To cut one, click **Run
workflow** on the release workflow in the Actions tab, or run `texlua
scripts/release.lua` (add `--dry-run` to preview) from your clone. Either
way stamps the date in the class, checks everything, and publishes a
GitHub Release with `bsu-thesis-template.zip` (just the files a student needs, the setup
guides, and the sample PDFs), `accessibility-report.pdf` (whether each
sample meets PDF/UA-2, in plain words), and `verapdf-detailed-reports.zip`
(veraPDF's own reports). The same results go at the top of the release
notes and on the project site's Accessibility page. Every CI run also
keeps the detailed reports as a download. The links under Samples point at the newest release's files by name, so keep
those file names the same.

## Maintaining

The [maintainer guide](docs/maintainers.md) explains how the class works,
the checks and CI, and how to release.

## Links

- Graduate College [formatting
  instructions](https://www.boisestate.edu/graduatecollege-success/thesis-and-dissertation/template-and-formatting/)
- [ScholarWorks](https://scholarworks.boisestate.edu/td/) collection of
  finished theses and dissertations
- For formatting help, email the primary maintainer listed in the [Contributors](#contributors) section.

## Contributors

- Amit Jain ([ajain@boisestate.edu](mailto:ajain@boisestate.edu)) is the primary maintainer. Please contact him with questions.
- Mike Stark: a complete rewrite at one point.
- Alex Feldman: help with maintenance.
- Graham Annett: help with maintenance.
- Dave Johnson: help with maintenance.
- Shane Panter: Update to modern LaTeX and accessibility standards.
