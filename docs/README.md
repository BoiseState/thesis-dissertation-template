# Setup Guides

Pick the guide for where you will write. Each one walks through getting the
template, setting up your computer (with a setup script or by hand),
building your first PDF, and checking it for accessibility.

| Guide | Use it if |
|---|---|
| [Windows](windows.md) | You write on Windows 10 or 11. |
| [Mac](mac.md) | You write on macOS. |
| [Linux](linux.md) | You write on Ubuntu, Debian, Fedora, or another distribution. |
| [Overleaf](overleaf.md) | You want to write in your browser with nothing to install. |

Overleaf is the quickest way to start. A local install takes longer to set
up but builds faster and works offline.

## Why LuaLaTeX and Accessible PDFs

Your thesis will be read by more people than your committee, and some of
them use a screen reader. The template builds a tagged PDF that meets
PDF/UA-2, the accessibility standard for PDFs that Section 508 and the ADA
Title II rule rely on. Tagging marks the headings, lists, tables, figures,
and reading order so assistive technology can follow them. You get this
without extra work, as long as you give every figure alt text. If you
forget, the build stops with an error.

The template uses LuaLaTeX because it is the only LaTeX engine that tags
math fully, so a screen reader can read your equations too. The LaTeX
tagging code is new, which is why you need TeX Live 2025 or later.

A few popular packages (caption, titlesec, subcaption, float, and others)
break tagging, so the class handles that formatting itself. Check the
[tagging status list](https://latex3.github.io/tagging-project/tagging-status/)
before you add a package. The
[Accessibility page](https://boisestate.github.io/thesis-dissertation-template/accessibility.html)
shows how the samples do against PDF/UA-2.

### Known Limitations

- **Code listings:** no syntax highlighting yet. Color itself is fine for
  accessibility, but no highlighter builds a valid tagged PDF as of TeX
  Live 2026: listings stops with a tagging error, piton builds a PDF that
  fails PDF/UA-2, and minted is listed as incompatible. The `code`
  environment uses tagged verbatim instead. Colored tokens in fancyvrb do
  pass, so a highlighter of our own is possible if upstream stays stuck.
- **biblatex:** the samples use BibTeX and natbib, because the LaTeX
  tagging project lists biblatex as only
  [partially compatible with tagging](https://latex3.github.io/tagging-project/tagging-status/),
  with open issues such as
  [biblatex `reading` style errors (#902)](https://github.com/latex3/tagging-project/issues/902).
  The class also loads natbib, which biblatex refuses to load beside, so
  switching means changing the class. Expect biblatex to warn
  `Patching footnotes failed` too. That comes from setspace redefining the
  footnote commands, not from tagging, and it shows up with tagging off.
- **MiKTeX:** works, and a weekly CI job builds and checks everything with
  it. It takes two extra steps: install Perl (such as Strawberry Perl) for
  its latexmk, and install the `tex-gyre` and `tex-gyre-math` packages in
  MiKTeX Console, since MiKTeX does not fetch the fonts the class asks for
  by name. The guides and the Windows script use TeX Live.
- **Windows CI:** the template's own Windows test builds the samples and
  checks the logs but does not run veraPDF. GitHub's Windows machines
  cannot run the Linux veraPDF image and have no quick way to install it.
  This does not affect you. veraPDF works on Windows, and the
  [Windows guide](windows.md) shows how to install it and check your PDF.
  Every platform builds the PDF with the same LuaLaTeX and class, so the
  Linux test covers accessibility. The setup script test also runs veraPDF
  on Windows whenever the setup scripts change.
- **Missing characters:** LuaTeX cannot stop the build on a character the
  font lacks (pdfTeX and XeTeX can, with `\tracinglostchars=3`), so a
  student only sees `Missing character` in the log. `check.lua` fails on
  it for the samples.
- **Landscape pages:** the Graduate College's Word template instructions say a
  landscape page gets a 1.5 in top margin and 1 in on the other sides. The class
  follows the written rule: it turns only the content, so the 1.5 in binding
  margin ends up at the top of every landscape page, and the page number prints
  sideways along the edge, the same as Word's. With `twoside`, even pages turn
  the other way so the binding margin still lands at the top.

## The Word Template

`Boise State Dissertation and Thesis Template.dotm` is the Graduate
College's Word template. With the `wordtemplate` class option, the LaTeX
class follows its formatting (margins, spacing, headings, page numbers, and
front matter), so check it if you are unsure what a page should look like.
The default classic look keeps the margins, spacing, page numbers, and
front pages but uses its own fonts, headings, and captions. You do not need Word to use the LaTeX
template.

## Maintainers

[maintainers.md](maintainers.md) explains how the class works, how it is
checked and released, and how to set up a clone to work on it.

## Getting Help

For formatting questions, email the primary maintainer listed in the
[README](../README.md#contributors).
