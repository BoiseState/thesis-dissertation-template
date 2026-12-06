# Writing in VS Code

The template comes set up for [VS Code](https://code.visualstudio.com) with
the LaTeX Workshop extension. The setup scripts install both. This page
covers the few things you need to know to write your thesis with them.

## Open the Folder, Not the File

Use **File > Open Folder** and pick the template folder (the one with
`bsu-cs.cls` in it). The `.vscode` settings in that folder are what make
the build work, and VS Code only reads them when you open the whole folder.

The first time, VS Code asks two things:

1. **Do you trust the authors of the files in this folder?** Click **Yes,
   I trust the authors**. In Restricted Mode, extensions do not run, so
   nothing builds.
2. **Install the recommended extensions?** Click **Install**. That gets you
   LaTeX Workshop and a spell checker.

## Build and View the PDF

Open `bsu-thesis-dissertation-template.tex` (or `bsu-proposal.tex`) and
save. LaTeX Workshop rebuilds the PDF every time you save. The first build
takes a few minutes while LuaLaTeX caches its fonts. After that it takes
seconds.

| To do this | Windows and Linux | Mac |
|---|---|---|
| Build now | Ctrl+Alt+B | Cmd+Option+B |
| Show the PDF in a tab | Ctrl+Alt+V | Cmd+Option+V |
| Jump from the source to the same spot in the PDF | Ctrl+Alt+J | Cmd+Option+J |
| Jump from the PDF to the source | Ctrl+click in the PDF | Cmd+click in the PDF |

Drag the PDF tab to the right side of the window so you can see the source
and the PDF at the same time.

## Errors and Warnings

When a build fails, the status bar at the bottom shows a red X. Open the
**Problems** panel (Ctrl+Shift+M, or Cmd+Shift+M on a Mac) to see the
errors and click one to jump to that line. Fix the first error first, since
one mistake often causes the rest.

The editor also underlines things as you type:

- **Spelling:** click the word, press Ctrl+. (Cmd+. on a Mac), and pick
  the right spelling or add the word to the dictionary.
- **chktex warnings:** common LaTeX slips, such as a missing `~` before
  `\ref` or the wrong kind of dash. They are the same warnings the
  template's own check uses.

If the build gets stuck or keeps failing after you fix the error, click
the **TeX** icon in the left sidebar, choose **Clean up auxiliary files**,
and build again.

## Commit Your Work

The **Source Control** panel (the branch icon in the left sidebar) lets you
commit and push to GitHub without a terminal. Commit at the end of every
writing session. A thesis that only lives on one laptop is one spilled
coffee away from gone.
