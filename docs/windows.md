# Using the Template on Windows

These steps get the template, set up your computer, and build your first
PDF. Plan on about an hour, most of it waiting for TeX Live to download.

## 1. Get the Template

Download the `bsu-thesis-template` ZIP (named for the release, like
`bsu-thesis-template-2026.12.14.zip`) from the newest release on the
template's GitHub page. It has just the files you need and the sample PDFs.
If there is no release yet, use **Code > Download ZIP** instead. Unzip it
somewhere you will remember, such as `Documents\thesis`. If you use git,
clone the repository instead so you can pull in fixes later.

Keep `bsu.cls`, `bsu-chicago.bst`, `latexmkrc`, and `references.bib` in
the same folder as your `.tex` file.

## 2. Set Up Your Computer

You can run the setup script (Option A) or do the same steps yourself
(Option B). Both end up in the same place.

### Option A: Run the Setup Script

The script installs TeX Live, VS Code, and the LaTeX Workshop extension,
skipping anything you already have, then builds the template to make sure
everything works. Open PowerShell in the template folder: in File Explorer,
right-click the folder and choose **Open in Terminal** (on Windows 10,
**Shift + right-click** and choose **Open PowerShell window here**). Then
run:

```
powershell -ExecutionPolicy Bypass -File scripts\install\windows.ps1
```

Add `-VeraPDF` to also install veraPDF for checking accessibility, or
`-NoEditor` to skip VS Code. When it finishes, open a new PowerShell window
so it picks up the new PATH, then skip to step 3.

### Option B: Set Up by Hand

#### Install TeX Live

The class needs TeX Live 2025 or later, because older versions cannot build
the tagged PDF that the accessibility rules require.

1. Download `install-tl-windows.exe` from the [TeX Live
   site](https://tug.org/texlive/windows.html).
2. Run it and pick the default (full) scheme. A full install is about 8 GB
   and includes LuaLaTeX, latexmk, BibTeX, and the Perl that latexmk needs.
3. Open a new Command Prompt or PowerShell window and make sure it worked:

   ```
   lualatex --version
   latexmk --version
   ```

   The first line of the `lualatex` output should say `TeX Live 2025` or
   later.

You can use MiKTeX instead, but it takes two extra steps: install Perl
(such as Strawberry Perl) for its latexmk, and install the `tex-gyre` and
`tex-gyre-math` packages in MiKTeX Console, since MiKTeX does not fetch
the fonts the class asks for by name. TeX Live is less work.

#### Pick an Editor

Any editor works because `latexmk` does the build. Two good options:

- [Visual Studio Code](https://code.visualstudio.com) with the [LaTeX
  Workshop](https://marketplace.visualstudio.com/items?itemName=James-Yu.latex-workshop)
  extension. Open the template folder in VS Code and it offers to install
  the extension. The folder's `.vscode` settings make it build with
  latexmk, and it shows the PDF next to your source every time you save. See [Writing in VS Code](vscode.md).
- [TeXstudio](https://www.texstudio.org). Go to **Options > Configure
  TeXstudio > Build** and set **Build & View** to use **Latexmk**. The
  templates also start with `% !TEX program = lualatex`, which TeXstudio
  reads.

## 3. Build

Open a terminal in the template folder and run:

```
latexmk bsu-thesis-dissertation-template.tex
```

The `latexmkrc` file tells latexmk to use LuaLaTeX and to run BibTeX for
you. Windows does not come with `make`, so use the `latexmk` command
directly. The first build takes a minute while LuaLaTeX caches its fonts,
and later builds are faster.

If you see `Missing \DocumentMetadata`, the first line of your `.tex` file
was removed. Put it back, it is what makes the PDF accessible.

## 4. Check Accessibility (Optional)

The template is set up to pass PDF/UA-2, but your own figures and tables
need alt text and header rows (see the template's Figures and Tables
chapters). To check your PDF yourself:

1. Install [veraPDF](https://verapdf.org/software/) (the setup script does
   this with `-VeraPDF`). It needs Java, which the installer will point you
   to.
2. Open the veraPDF GUI, choose your PDF, pick the **PDF/UA-2** profile, and
   click **Validate**.

If you cloned the repository, `texlua scripts/check.lua` builds and checks
the templates the same way CI does.

## Getting Help

For formatting questions, email the primary maintainer listed in the [README](../README.md#contributors).
