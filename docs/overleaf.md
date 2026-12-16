# Using the Template on Overleaf

[Overleaf](https://www.overleaf.com) runs LaTeX in your browser, so there is
nothing to install. Boise State students can sign up with their university
email.

## 1. Upload the Template

1. Download the `bsu-thesis-template` ZIP (named for the release, like
   `bsu-thesis-template-2026.12.14.zip`) from the newest release on the
   template's GitHub page (or use **Code > Download ZIP** if there is no
   release yet). Do not unzip it.
2. In Overleaf, click **New Project > Upload Project** and choose the ZIP
   file.

## 2. Set the Compiler

The class only builds with LuaLaTeX, and Overleaf uses pdfLaTeX unless you
change it.

1. Click **Menu** in the top left.
2. Set **Compiler** to **LuaLaTeX**.
3. Set **TeX Live version** to the newest one listed. It must be 2025 or
   later, because older versions cannot build the tagged PDF that the
   accessibility rules require.
4. Set **Main document** to `bsu-thesis-dissertation-template.tex` (or
   `bsu-proposal.tex` for a proposal).

Click **Recompile**. The first build is slow while LuaLaTeX caches its
fonts.

## 3. Write

Edit the `.tex` file you set as the main document. Keep `bsu.cls`,
`bsu-chicago.bst`, `latexmkrc`, and `references.bib` in the project. Upload your figures with
the **Upload** button in the file list, and put your citations in
`references.bib`.

You can delete the other template file, the `docs` and `scripts` folders,
the `Makefile`, and `.chktexrc`, plus the `.github` folder if you used
**Code > Download ZIP**. Overleaf does not use them.

If you see `Missing \DocumentMetadata`, the first line of your `.tex` file
was removed. Put it back, it is what makes the PDF accessible. If you see
`LuaTeX is required`, the compiler is still set to pdfLaTeX.

## 4. Check Accessibility (Optional)

The template is set up to pass PDF/UA-2, but your own figures and tables
need alt text and header rows (see the template's Figures and Tables
chapters). Overleaf does not run veraPDF, so download your PDF and check it
on your own computer:

1. Click the download button above the PDF preview.
2. Install [veraPDF](https://verapdf.org/software/) (it needs Java).
3. Open the veraPDF GUI, choose your PDF, pick the **PDF/UA-2** profile, and
   click **Validate**.

Overleaf's guide to [creating accessible
PDFs](https://docs.overleaf.com/writing-and-editing/creating-accessible-pdfs)
covers more.

## Getting Help

For formatting questions, email the primary maintainer listed in the [README](../README.md#contributors).
