# Maintainer Guide

This guide is for whoever maintains the template in the
[BoiseState](https://github.com/BoiseState/thesis-dissertation-template)
repository. The modern version was built in a fork and merged in, so the
first section lists the setup the upstream repository needs once. The rest
explains how the class works, how it is checked, and how to release it.

## After the Merge: One-Time Setup

Do these once in the upstream repository.

1. **Check that Actions runs.** Actions is on and allows all actions as of
   December 2026, so the workflows in `.github/workflows` run without
   changes. They use `actions/checkout`, `actions/upload-artifact`,
   `TeX-Live/setup-texlive-action`, and the `verapdf/cli` Docker image. If
   the organization ever restricts actions, allow those.
2. **Run the workflows by hand once.** In the Actions tab, run **check** and
   **install-scripts** with **Run workflow** to confirm both pass in the
   upstream repository. install-scripts installs all of TeX Live on four
   machines, so it takes 30 to 60 minutes.
3. **Let the release workflow publish.** `release.yml` asks for
   `contents: write` so it can create releases. If the organization caps
   workflow permissions and the first release fails with a 403 error, go to
   **Settings > Actions > General > Workflow permissions** and choose
   **Read and write permissions**.
4. **Protect master (optional).** In **Settings > Branches**, require the
   status checks `check (ubuntu-latest)`, `check (macos-latest)`, and
   `check (windows-latest)` before merging pull requests.
5. **Fill in the clone URL.** `docs/mac.md` and `docs/linux.md` say
   `git clone <repository URL> thesis`. Replace the placeholder with
   `https://github.com/BoiseState/thesis-dissertation-template.git`.
6. **Let the release script find the default branch.**
   `scripts/release.lua` reads origin's default branch from
   `refs/remotes/origin/HEAD`. If a clone does not have it, run
   `git remote set-head origin --auto` once.
7. **Cut the first release.** See [Releasing](#releasing). Until there is a
   release, the setup guides tell students to use **Code > Download ZIP**.
8. **Check the badges and sample links.** The README's badges and Samples
   links are relative (`../../actions/...`, `../../releases/...`), so they
   follow whichever repository shows the README and need no edit after the
   merge. Badges show "no status" until each workflow runs once, and the
   sample links work after the first release. The student ZIP's README
   gets absolute links for the repository that built it (`check.lua`
   rewrites them using `GITHUB_REPOSITORY`).
9. **Update the contacts.** The README's Contributors section names the
   primary maintainer, and the setup guides and the sample's Getting Help
   section point students there. Keep that name and email current.
10. **Tell the Graduate College.** Their formatting page links to this
   repository. Students now need LuaLaTeX and TeX Live 2025 or later, and
   Overleaf users must change the compiler, so their instructions may need
   a note.
11. **Turn on the pre-push hook in your clone** (every maintainer, once per
    clone):

    ```
    git config core.hooksPath .githooks
    ```

## What Is in the Repository

| Path | What it is |
|---|---|
| `bsu-cs.cls` | The class. Everything about formatting lives here. |
| `bsu-thesis-dissertation-template.tex` | Thesis, dissertation, and project report sample. It doubles as the formatting guide for students. |
| `bsu-proposal.tex` | Proposal sample. |
| `references.bib` | Example bibliography used by both samples. |
| `bsu-chicago.bst` | Author-date reference style matching the Word template: `chicagoa.bst` with full first names and the year as "2011." The class loads natbib and sets the citation punctuation and list layout. |
| `latexmkrc` | Makes `latexmk` and Overleaf build with LuaLaTeX and run BibTeX. |
| `figures/` | Example figure (`points-by-team.pdf`) and its pgfplots source. |
| `docs/` | Student setup guides, this guide, and the Graduate College Word template (`.dotm`). |
| `scripts/check.lua` | Builds and checks everything. See [Checks](#checks). |
| `scripts/install/` | Setup scripts for student computers. See [Setup Scripts](#setup-scripts). |
| `.githooks/pre-push` | Runs the check before every push. |
| `.github/workflows/` | CI: `check.yml`, `install-scripts.yml`, `release.yml`. |
| `.github/tl-packages.txt` | TeX Live packages CI installs. |
| `Makefile` | Shortcuts for macOS and Linux (`make`, `make check`, `make figures`, `make clean`). |

The sample PDFs are not committed. CI builds them, and releases publish
them.

## How the Class Works

### Source of Truth

`docs/Boise State Dissertation and Thesis Template.dotm` is the Graduate
College's Word template, and the class copies its formatting: margins,
spacing, heading styles, captions, page numbers, and the title, copyright,
and approval pages. When the Graduate College updates the Word template,
replace the `.dotm` and compare page by page.

To read the Word template's exact settings, unzip the `.dotm` and read
`word/document.xml` and `word/styles.xml`. Look at the run properties
(`w:rPr`: size, bold, caps) and real tab characters (`w:tab` inside a run),
not just the text. Tab stop definitions (`w:tabs` inside `w:pPr`) are not
tabs in the text, and mixing the two up once put the approval page
indents in the wrong place.

### Accessibility

The class builds a tagged PDF that meets PDF/UA-2. Three things make that
work:

- `\DocumentMetadata{lang=en-US, pdfstandard=ua-2, tagging=on}` at the top
  of each `.tex` file turns on the LaTeX tagging code. The class stops with
  an error if it is missing.
- LuaLaTeX is required (`\RequireLuaTeX`), since it is the only engine that
  tags math fully.
- The class only loads packages the LaTeX project lists as compatible with
  tagging. Check the [tagging status
  list](https://latex3.github.io/tagging-project/tagging-status/) before
  adding one. caption, listings, minted, titlesec, tocloft, float,
  subcaption, and multirow currently break tagging, which is why the class
  formats captions, the table of contents, and headings itself.

An image without alt text is a hard error (the tagging code's
`alt-text-missing` message is raised to an error), because otherwise the
file name is used as alt text and validators still pass.

### Fragile Spots

These parts of the class work with internals of the LaTeX tagging code
(latex-lab). A TeX Live update can break them, and the weekly CI run is
there to catch that.

- **Table of contents lines** (`\bsu@tocline`) copy the kernel's
  `\@dottedtocline` with its tagging hooks, because the tagging code's
  version ignores the indents the Word template needs.
- **Captions** (`\@makecaption`) are redefined at `begindocument/end`,
  after the tagging code defines its own, and keep its tagging sockets.
- **The code environment** replaces `\@xverbatim` so verbatim reads up to
  `\end{code}`, then closes the verbatim and the figure with real `\end`
  commands so the tagging code sees ordinary environments.
- **longtable captions** (`\bsu@LTmakecaption`) replace the tagging code's
  `\LT@makecaption` at `\begin{document}`, after the tagging code patches
  longtable, and keep its parbox socket settings.
- **Appendices** use a copy of the original `\chapter` made with
  `\NewCommandCopy`, not `\let`, because `\chapter` is a robust command.

### Measured Values

Two spacings were measured from the built PDF with `pdftotext -bbox`,
because they depend on how TeX places the first line of a page:

- `\bsu@headdrop` (46.5 pt) puts the capitals of chapter and front matter
  headings 2 in from the top of the page.
- `\vspace*{65pt}` on the title page puts the title 2.25 in from the top.

If you change the font, spacing, or `geometry` settings, measure again: the
top of the capitals should be at 144 pt (2 in) and 162 pt (2.25 in).

## Checks

```
texlua scripts/check.lua
```

This lints the class, the samples, and the figure source with chktex,
builds both samples and three variants with other class options
(`dissertation,oneside`, `project` with a Creative Commons license, and
`dissertation,proposal`), fails on any warning in the final build logs, and
validates every PDF with veraPDF against PDF/UA-2. The variants are defined at the top of
`check.lua`. Add one there when you add a class option.

- `--no-verapdf` skips veraPDF.
- `--reports` saves two veraPDF HTML reports per PDF in `build/verapdf`:
  `NAME-summary.html` (result, counts, and failed rules) and
  `NAME-verbose.html` (every rule in the profile, passed or failed). In
  GitHub Actions the check also adds a results table to the run's summary
  page.
- `--package` also builds `build/bsu-thesis-template.zip`, the student ZIP.
  Its contents are the `student_files` list in `check.lua`.
- `VERAPDF` overrides the veraPDF command, for example
  `VERAPDF="docker run --rm -v \"$PWD\":/work -w /work verapdf/cli:v1.30.4"`.

### Zero Warnings

The check holds the build at zero warnings: any line in a final log with
`Warning`, an overfull or underfull box, or a missing character fails it,
and so does any chktex warning. When a change trips it, fix the cause.
Suppress a warning only when it is wrong, and say why next to it:

- chktex settings are in `.chktexrc`. It tells chktex that `code` is a
  verbatim environment and lists commands that stand alone on a line.
- `bsu-cs.cls` turns off three chktex warnings for the whole file (1, 15,
  and 17) and one on a single line (39), with a comment on each. chktex
  lints document text and misreads macro code.
- The approval page sets `\hbadness` to 10000. Its text is the student's
  name, title, and committee, and the title paragraph is justified with no
  hyphenation as in Word, so loose lines there depend on what students type
  and are not a class bug.

- The one log warning the check lets through is LaTeX's "You have
  requested release ... but only release ... is available". It means the
  system's TeX Live has packages newer than its LaTeX kernel (Fedora's
  TeX Live 2026 does this), which a student cannot fix in the template. The
  check prints a note instead.
- `.chktexrc` clears the extra rules some systems add to chktex (Ubuntu
  adds one that flags the code environment), so lint results match
  everywhere.

LaTeX Workshop runs chktex while you type if you turn on
`latex-workshop.linting.chktex.enabled`, and it reads the same
`.chktexrc`.

Install veraPDF with `brew install verapdf` on a Mac, or
`scripts/install/<platform> --verapdf` elsewhere. `make check` and the
pre-push hook run the same script.

## Continuous Integration

### check.yml

Runs on every push to master, every pull request, every Monday at 09:00
UTC, and by hand. It installs TeX Live on Linux, macOS, and Windows with
`setup-texlive-action` and runs `check.lua`:

- Linux runs veraPDF from the `verapdf/cli` Docker image, uploads the
  student ZIP, and uploads the veraPDF reports (even when the check fails).
  The run's summary page shows the results table and links the reports.
- macOS installs veraPDF with Homebrew.
- Windows has no veraPDF, so it builds and checks the logs only.
- A fourth job, **check (TeX Live 2025)**, runs the full check on Linux
  with TeX Live 2025, the oldest version the class and setup scripts
  accept. Two packages had other names then (`pdfmanagement-testphase`,
  and `l3backend` before it moved into `l3kernel`), so the job rewrites the
  package list. If it fails after a class change, either fix the class or
  raise the minimum in `\NeedsTeXFormat`, `common.sh`, `windows.ps1`, and
  the docs together.

The Monday run catches TeX Live updates that break the class even when
nobody has pushed. GitHub turns off scheduled runs after 60 days with no
activity in the repository; if that happens, turn it back on in the
Actions tab (**check > Enable workflow**).

Dependabot (`.github/dependabot.yml`) opens a pull request each month
when an action used in the workflows has a new release.

### tl-packages.txt

CI installs only the packages in `.github/tl-packages.txt`, not all of TeX
Live, which keeps the runs to a few minutes. Keep it current:

- If setup fails with `PackageNotFound`, a package was renamed or merged
  upstream. In 2026, `l3backend` was merged into `l3kernel` and
  `pdfmanagement-testphase` became `pdfmanagement`. Look the name up on
  [CTAN](https://ctan.org) or with `tlmgr info <name>` and fix the list.
- If a build fails with ``File `something.sty' not found``, the class or a
  sample now uses a package that is not in the list. Run
  `tlmgr search --global --file something.sty` to find the package and add
  it.

### install-scripts.yml

Runs each setup script on a fresh Ubuntu, Fedora (container), macOS, and
Windows machine with `--verapdf` and no editor, then runs `check.lua` with
what the script installed. It runs when anything in `scripts/install/`
changes, or by hand. Each job downloads all of TeX Live, so expect 30 to
60 minutes.

### release.yml

Runs when a date tag (such as `2026.12.03`) is pushed. It runs the full check and publishes a
GitHub Release with the student ZIP, both sample PDFs, and
`verapdf-reports.zip`.

## Releasing

Releases are named for the day they are made, like `2026.12.03`. A second
release on the same day gets a number after the date (`2026.12.03.2`).

1. Make sure the check workflow passes on the default branch.
2. From an up to date clone of the default branch with no changes, run:

   ```
   texlua scripts/release.lua --dry-run
   texlua scripts/release.lua
   ```

   The dry run shows the tag and every command without changing anything.
   The real run puts the date in the `\ProvidesClass` line of
   `bsu-cs.cls`, runs the full check, commits, tags, and pushes the commit
   and the tag.
3. The release workflow builds everything and publishes the release.
   Students download `bsu-thesis-template.zip` from it. The README's
   Samples links use GitHub's `releases/latest/download/<file>` URLs, so
   they pick up the new release on their own as long as the asset names in
   `release.yml` stay the same.

## Setup Scripts

`scripts/install/` has one script per platform (`windows.ps1`, `mac.sh`,
`ubuntu.sh`, `fedora.sh`), with shared bash helpers in `common.sh`. Each
installs TeX Live 2025 or later, latexmk, VS Code, and LaTeX Workshop,
skipping anything installed, and builds the sample once. `--verapdf`
(`-VeraPDF`) adds veraPDF.

- On Ubuntu and Fedora, the scripts use the distribution's TeX Live when it
  is 2025 or later and otherwise install TeX Live from tug.org.
- veraPDF is pinned to the same version everywhere: the `verapdf/cli`
  Docker tag in `check.yml`, `release.yml`, and the docs, and
  `VERAPDF_VERSION` in `common.sh` and `$VeraPdfVersion` in `windows.ps1`.
  Change them together. Homebrew on macOS installs its current version.
- veraPDF on Linux and Windows is installed with its IzPack installer and
  an auto-install file. The pack names in that file must match veraPDF's
  own
  [docker-install.xml](https://github.com/veraPDF/veraPDF-apps/blob/integration/docker-install.xml);
  if veraPDF renames its packs, update both copies (`common.sh` and
  `windows.ps1`).
- `scripts/README.md` lists every option.

## Known Limitations

- **Code listings:** no syntax highlighting, since listings and minted
  break tagging. The `code` environment uses tagged verbatim instead.
- **biblatex:** only partly compatible with tagging, so the samples use
  BibTeX. As of TeX Live 2026, biblatex builds a PDF that passes PDF/UA-2
  but warns `Patching footnotes failed`, because the tagging code replaces
  the footnote commands it patches. Switch when that warning goes away.
- **MiKTeX:** its latexmk needs a separate Perl install. The guides and the
  Windows script use TeX Live.
- **Windows CI:** builds and checks logs but does not run veraPDF.
- **Missing characters:** LuaTeX cannot stop the build on a character the
  font lacks (pdfTeX and XeTeX can, with `\tracinglostchars=3`), so a
  student only sees `Missing character` in the log. `check.lua` fails on
  it for the samples.
- **Landscape pages:** pdflscape turns the whole page, so the page number
  and the 1.5 in binding margin turn with it.
- **Sample PDFs online:** the fork planned to publish them with GitHub Pages
  on every push but did not set it up. Until then, they are on releases and
  in the check workflow's downloads.
