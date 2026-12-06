# Maintainer Guide

This guide is for whoever maintains the template in the
[BoiseState](https://github.com/BoiseState/thesis-dissertation-template)
repository. It explains how the class works, how it is checked, and how to
release it.

## Getting Started

1. **Turn on the pre-push hook** in your clone:
   `git config core.hooksPath .githooks`. It runs the full check before
   every push.
2. **Keep the Contributors section current.** The README lists the primary
   maintainer's name and email, and the setup guides and the sample's
   Getting Help section send students there.
3. **Optional: protect master.** In **Settings > Branches**, require the
   `check` jobs to pass before merging. master is not protected yet.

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
| `docs/` | Student setup guides, this guide, and the Graduate College Word template (`.dotm`). Also the GitHub Pages site (`_config.yml`, `_layouts/`, `assets/`). See [pages.yml](#pagesyml). |
| `scripts/check.lua` | Builds and checks everything. See [Checks](#checks). |
| `build.lua`, `testfiles/` | l3build regression tests for the class. See [Regression Tests](#regression-tests). |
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
top of the capitals should be at 144 pt (2 in) and 162 pt (2.25 in). The
layout test pins the heading drop, so update it with `l3build save layout`.

## Checks

```
texlua scripts/check.lua
```

This runs the class's regression tests, lints the class, the samples, and
the figure source with chktex, builds both samples and three variants with
other class options (`dissertation,oneside`, `project` with a Creative
Commons license, and `dissertation,proposal`), fails on any warning in the
final build logs, and validates every PDF with veraPDF against PDF/UA-2. The
variants are defined at the top of `check.lua`. Add one there when you add a
class option.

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

### Regression Tests

`testfiles/*.lvt` are [l3build](https://ctan.org/pkg/l3build) tests. Each
one prints values the class sets, and `l3build check` compares the output
with the saved `.tlg` file next to it:

- `layout.lvt`: margins, spacing, indent, font size, the heading drop, and
  the citation punctuation and reference list layout.
- `numberword.lvt`: chapter numbers in words and the chapter prefix.
- `options.lvt`: what each class option does, the PDF title option, the
  missing-information warnings, and the unknown-option error.

The tests print values rather than whole pages, so they do not break when
TeX Live changes how it lays out boxes. When a test fails, the difference
is in `build/l3build/test/NAME.luatex.diff`. If the change is intended (say
the Graduate College changes a margin), run `l3build save NAME` and commit
the new `.tlg`. Add a test, or a `\TEST` to an existing one, when you add
an option or a value that has to match the Word template.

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

GitHub's Ubuntu runners download packages from Azure's Ubuntu mirror, which
is sometimes slow enough to run past the timeout. Before the Ubuntu job
installs anything, `.github/apt-mirror.sh` times a few mirrors and lists
the fastest first. The job log shows the speeds it measured.

### retry.yml

GitHub sometimes has no macOS runner free. The job waits about 15 minutes,
gets cancelled without running a step, and the run shows as failed. When a
check, install-scripts, or release run fails that way, `retry.yml` reruns
its failed jobs, up to 2 more times. It leaves real failures alone, and
skips a run whose branch has newer commits (a rerun would cancel the newer
run). If all three tries find no runner, rerun the job by hand later.

### release.yml

Runs when you click **Run workflow** on it in the Actions tab, or when a
date tag (such as `2026.12.03`) is pushed. It runs the full check and
publishes a GitHub Release with the student ZIP, both sample PDFs,
`accessibility-report.pdf`, and `verapdf-detailed-reports.zip`, and puts
the accessibility results table at the top of the release notes.

From **Run workflow**, it first runs `release.lua --ci`, which stamps the
date in the class, commits, and tags, but does not push. Only after the
check passes does it push the commit and tag to master and publish. It
does all of that in one run because a tag pushed from a workflow does not
start other workflows. The release commit is made by
`github-actions[bot]`, so master must allow that account to push (it is
not protected today).

It asks for `contents: write`. If the organization caps workflow
permissions and the release fails with a 403, set **Settings > Actions >
General > Workflow permissions** to **Read and write permissions**.

### pages.yml

Builds `docs/` with Jekyll and deploys it to GitHub Pages whenever a push
to master changes `docs/` and after every release. Before the build it
copies the two sample PDFs from the latest release into `docs/samples/`,
where `docs/samples.html` shows them in the browser's PDF viewer (release
downloads always save to disk instead). It also downloads
`verapdf-detailed-reports.zip` from the latest release, puts its
`results.json` in `docs/_data/accessibility.json` and its HTML reports in
`docs/reports/`, and `docs/accessibility.html` turns them into the
Accessibility page. A release from before `results.json` existed has
none, so the page says the results come with the next release. The guides
stay plain markdown, so they still read fine on GitHub and in the student
ZIP. The look lives in
`docs/_layouts/default.html` and `docs/assets/css/site.css`, and the nav
list is in `docs/_config.yml`. Add a new guide to that list or it will not
show up in the nav. **Settings > Pages > Source** must be **GitHub
Actions**.

## Releasing

Releases are named for the day they are made, like `2026.12.03`. A second
release on the same day gets a number after the date (`2026.12.03.2`).

First make sure the check workflow passes on master. Then cut the release
from GitHub or from your own clone. Both give the same result.

### From GitHub

You need write access to the repository. Nothing has to be installed.

1. Open the **Actions** tab and pick **release** in the list on the left.
2. Click **Run workflow**, leave the branch set to **master**, and click
   the green **Run workflow** button.
3. Wait about 3 minutes. The run stamps the date in the class, runs the
   full check, pushes a `Release <tag>` commit and the tag to master, and
   publishes the release. If the check fails, nothing is pushed or
   published, so fix the problem and run it again.
4. Pull master in your clone to get the release commit.

If someone pushes to master while the run is going, the push step fails
and nothing is published. Run the workflow again.

### From Your Clone

From an up to date clone of master with no changes, run:

```
texlua scripts/release.lua --dry-run
texlua scripts/release.lua
```

The dry run shows the tag and every command without changing anything. The
real run puts the date in the `\ProvidesClass` line of `bsu-cs.cls`, runs
the full check, commits, tags, and pushes the commit and the tag. Pushing
the tag starts the release workflow, which builds everything again and
publishes the release.

### After a Release

Students download `bsu-thesis-template.zip` from the release. The README's
Samples links use GitHub's `releases/latest/download/<file>` URLs, so they
pick up the new release on their own as long as the asset names in
`release.yml` stay the same. The pages workflow runs after every release
and puts the new sample PDFs and accessibility results on the project
site.

The README's badges and Samples links are relative (`../../actions/...`,
`../../releases/...`), so they point at whichever repository shows the
README. When CI builds the student ZIP, `check.lua` makes them absolute for
that repository. If `release.lua` cannot find the default branch, run
`git remote set-head origin --auto` once in that clone.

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
- **Sample PDFs online:** the [project site](https://boisestate.github.io/thesis-dissertation-template/)
  links to the samples on the latest release, so it shows the last release,
  not master. The check workflow's downloads have the PDFs for every push.
