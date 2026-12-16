-- Build the templates and check that the PDFs are accessible.
--
-- Run with texlua, which comes with every TeX Live install, so this works
-- the same on Windows, macOS, and Linux:
--
--   texlua scripts/check.lua              lint, build, check logs, run veraPDF
--   texlua scripts/check.lua --no-verapdf skip veraPDF
--   texlua scripts/check.lua --no-l3build skip the regression tests
--   texlua scripts/check.lua --package    also build the student ZIP
--   texlua scripts/check.lua --reports    also save veraPDF reports
--
-- --reports writes two HTML reports per PDF to build/verapdf: NAME-summary
-- (pass or fail, counts, and any failed rules) and NAME-verbose (every rule
-- in the profile, passed or failed). It also writes a plain-language report
-- for people who are not LaTeX or PDF experts: build/accessibility-report.pdf
-- (itself a tagged PDF that gets the same check) and the same table in
-- Markdown in build/accessibility-summary.md, which a release puts at the top
-- of its notes, and as JSON in build/verapdf/results.json for the project
-- site. In GitHub Actions the check also adds a table of the veraPDF
-- results to the run's summary page.
--
-- It runs the class's regression tests (l3build check, tests in testfiles/),
-- lints the LaTeX sources with chktex (settings in .chktexrc), and fails
-- on any warning in the build logs, so the build stays at zero warnings.
--
-- Besides the two templates, it builds variants with other class options
-- (in build/) so a change that breaks only one option is caught.
--
-- Set VERAPDF to another command, such as a docker run line, to use a
-- veraPDF that is not on PATH.

local windows = os.type == "windows"
local sep = windows and "\\" or "/"

local templates = { "bsu-thesis-dissertation-template", "bsu-proposal" }

-- Each variant copies a template and makes text replacements in it.
local variants = {
  {
    name = "dissertation-oneside",
    from = "bsu-thesis-dissertation-template",
    edits = {
      { "\\documentclass[thesis]{bsu}",
        "\\documentclass[dissertation,oneside]{bsu}" },
    },
  },
  {
    name = "project-license",
    from = "bsu-thesis-dissertation-template",
    edits = {
      { "\\documentclass[thesis]{bsu}", "\\documentclass[project]{bsu}" },
      { "% \\license[by-nc.pdf]{Creative Commons Attribution-NonCommercial 4.0\n%   International License}",
        "\\license{Creative Commons Attribution-NonCommercial 4.0\n  International License}" },
    },
  },
  {
    name = "thesis-wordtemplate",
    from = "bsu-thesis-dissertation-template",
    edits = {
      { "\\documentclass[thesis]{bsu}",
        "\\documentclass[thesis,wordtemplate]{bsu}" },
    },
  },
  {
    name = "dissertation-proposal",
    from = "bsu-proposal",
    edits = {
      { "\\documentclass[thesis,proposal]{bsu}",
        "\\documentclass[dissertation,proposal]{bsu}" },
    },
  },
}

-- Files a student needs, for the release ZIP.
local student_files = {
  "README.md",
  "LICENSE",
  "Makefile",
  ".chktexrc",
  ".vscode/extensions.json",
  ".vscode/settings.json",
  "scripts/README.md",
  "scripts/check.lua",
  "docs/maintainers.md",
  "bsu.cls",
  "bsu-thesis-dissertation-template.tex",
  "bsu-proposal.tex",
  "references.bib",
  "bsu-chicago.bst",
  "latexmkrc",
  "figures/README.md",
  "figures/points-by-team.pdf",
  "figures/points-by-team.tex",
  "docs/README.md",
  "docs/Boise State Dissertation and Thesis Template.dotm",
  "docs/windows.md",
  "docs/mac.md",
  "docs/linux.md",
  "docs/overleaf.md",
  "docs/vscode.md",
  "scripts/install/common.sh",
  "scripts/install/mac.sh",
  "scripts/install/ubuntu.sh",
  "scripts/install/fedora.sh",
  "scripts/install/windows.ps1",
}

-- LaTeX sources to lint.
local sources = {
  "bsu.cls",
  "bsu-thesis-dissertation-template.tex",
  "bsu-proposal.tex",
  "figures/points-by-team.tex",
}

-- Log lines that fail the check. latexmk keeps the log of the last pass, so
-- warnings that only mean "rerun" are gone by then and anything left is real.
local log_problems = {
  "Warning",
  "Overfull \\[hv]box",
  "Underfull \\[hv]box",
  "Missing character",
}

local function native(path)
  return (path:gsub("/", sep))
end

local function run(cmd)
  print("> " .. cmd)
  local ok = os.execute(cmd)
  return ok == true or ok == 0
end

local function read(path)
  local f = assert(io.open(path, "rb"))
  local text = f:read("a")
  f:close()
  return text
end

local function write(path, text)
  local f = assert(io.open(path, "wb"))
  f:write(text)
  f:close()
end

local function replace(text, old, new)
  local i, j = text:find(old, 1, true)
  assert(i, "variant edit not found: " .. old)
  return text:sub(1, i - 1) .. new .. text:sub(j + 1)
end

local function build(tex, outdir)
  local cmd = "latexmk -interaction=nonstopmode -halt-on-error"
  if outdir then
    cmd = cmd .. " -outdir=" .. outdir
  end
  return run(cmd .. " " .. native(tex))
end

-- A package newer than the LaTeX kernel installed with it gives this
-- warning. It means the system's TeX Live packages are out of step (as in
-- some Fedora releases), not that the template is wrong, so note it and go
-- on.
local skew_warning = "LaTeX Warning: You have requested release"

local function check_log(log)
  local ok = true
  for line in read(log):gmatch("[^\n]+") do
    if line:find(skew_warning, 1, true) then
      print(log .. ": note: TeX Live's packages are newer than its LaTeX"
        .. " kernel; update TeX Live to clear this (" .. line .. ")")
    else
      for _, pattern in ipairs(log_problems) do
        if line:find(pattern) then
          print(log .. ": " .. line)
          ok = false
        end
      end
    end
  end
  return ok
end

local function lint()
  local cmd = "chktex -l .chktexrc -q -v0 "
    .. table.concat(sources, " ") .. " 2>&1"
  print("> " .. cmd)
  local pipe = assert(io.popen(cmd))
  local out = pipe:read("a")
  pipe:close()
  -- MiKTeX prints this when run as an administrator, as on a CI runner. It
  -- is not a lint warning.
  out = out:gsub("[^\n]*security risk: running with elevated privileges[^\n]*\n?", "")
  if out:find("%S") then
    io.write(out)
    print("chktex found warnings")
    return false
  end
  return true
end

local verapdf_cmd = (os.getenv("VERAPDF") or "verapdf") .. " --flavour ua2 "
local reports_dir = "build/verapdf"

local function capture(cmd)
  local pipe = assert(io.popen(cmd))
  local out = pipe:read("a")
  pipe:close()
  return out
end

-- Validates one PDF against PDF/UA-2 and returns a result table with the
-- rule and check counts from veraPDF's JSON report.
local function verapdf(pdf, reports)
  local json = capture(verapdf_cmd .. "--format json " .. pdf)
  local function count(key)
    return tonumber(json:match('"' .. key .. '"%s*:%s*(%d+)')) or 0
  end
  local result = {
    pdf = pdf,
    ok = json:find('"compliant"%s*:%s*true') ~= nil,
    passed_rules = count("passedRules"),
    failed_rules = count("failedRules"),
    passed_checks = count("passedChecks"),
    failed_checks = count("failedChecks"),
  }
  if reports then
    local name = pdf:gsub("^build/", ""):gsub("%.pdf$", "")
    local out = native(reports_dir .. "/" .. name)
    run(verapdf_cmd .. "--format html " .. pdf .. " > " .. out .. "-summary.html")
    run(verapdf_cmd .. "--format html --success " .. pdf .. " > " .. out
      .. "-verbose.html")
  end
  if result.ok then
    print("PDF/UA-2 pass: " .. pdf)
  else
    -- Show the failed rules in the log.
    print(capture(verapdf_cmd .. "--format text --verbose " .. pdf .. " 2>&1"))
    print("PDF/UA-2 fail: " .. pdf)
  end
  return result
end

-- In GitHub Actions, add a table of veraPDF results to the run's summary.
local function step_summary(results)
  local path = os.getenv("GITHUB_STEP_SUMMARY")
  if not path or #results == 0 then
    return
  end
  local lines = {
    "## PDF/UA-2 Accessibility (veraPDF)",
    "",
    "| PDF | Result | Rules passed | Rules failed | Checks passed | Checks failed |",
    "|---|---|---:|---:|---:|---:|",
  }
  for _, r in ipairs(results) do
    lines[#lines + 1] = string.format("| `%s` | %s | %d | %d | %d | %d |",
      r.pdf, r.ok and "Pass" or "**Fail**", r.passed_rules, r.failed_rules,
      r.passed_checks, r.failed_checks)
  end
  local f = assert(io.open(path, "a"))
  f:write(table.concat(lines, "\n") .. "\n\n")
  f:close()
end

-- Plain names for the PDFs in the accessibility report.
local pdf_titles = {
  ["bsu-thesis-dissertation-template.pdf"] = "Thesis and dissertation sample",
  ["bsu-proposal.pdf"] = "Proposal sample",
  ["build/dissertation-oneside.pdf"] = "Dissertation, one-sided layout",
  ["build/project-license.pdf"] = "Project with a Creative Commons license",
  ["build/dissertation-proposal.pdf"] = "Dissertation proposal",
  ["build/thesis-wordtemplate.pdf"] = "Thesis with the Word template look",
}

local function pdf_title(pdf)
  return pdf_titles[pdf] or pdf
end

local function verapdf_version()
  local line = capture(verapdf_cmd:gsub("%-%-flavour ua2 $", "")
    .. "--version 2>&1"):match("veraPDF [%d.]+")
  return line or "veraPDF"
end

-- The release this report is for: RELEASE_TAG (set by release.yml), the
-- tag in GitHub Actions, or a local build.
local function release_name()
  local tag = os.getenv("RELEASE_TAG")
  if tag and tag ~= "" then
    return "release " .. tag
  end
  local ref = os.getenv("GITHUB_REF_NAME")
  if os.getenv("GITHUB_REF_TYPE") == "tag" and ref then
    return "release " .. ref
  end
  return "a local build"
end

-- 52173 becomes 52,173.
local function thousands(n)
  local text = tostring(n)
  repeat
    local count
    text, count = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
  until count == 0
  return text
end

local function today()
  return os.date("%B ") .. tonumber(os.date("%d")) .. os.date(", %Y")
end

local function tex_escape(text)
  return (text:gsub("[\\{}%%&#_$^~]", function(c)
    return "\\char`\\" .. c .. "\\relax{}"
  end))
end

-- Writes build/accessibility-summary.md: the results in plain words for
-- the top of the release notes.
local function write_summary_md(results, version)
  local lines = {
    "## Accessibility",
    "",
    "Each sample PDF was checked against PDF/UA-2, the accessibility "
      .. "standard for PDF files, with " .. version .. ". A PDF that meets "
      .. "it works with screen readers: its headings, lists, tables, "
      .. "figures, and reading order are marked so assistive technology "
      .. "can follow them.",
    "",
    "| Document | Meets PDF/UA-2 | Checks passed | Checks failed |",
    "|---|---|---:|---:|",
  }
  for _, r in ipairs(results) do
    lines[#lines + 1] = string.format("| %s | %s | %s | %s |",
      pdf_title(r.pdf), r.ok and "Yes" or "**No**",
      thousands(r.passed_checks), thousands(r.failed_checks))
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "`accessibility-report.pdf` has the same results as "
    .. "a one-page report. `verapdf-detailed-reports.zip` lists every rule "
    .. "veraPDF checked, for whoever maintains the template."
  write("build/accessibility-summary.md", table.concat(lines, "\n") .. "\n")
end

local function json_string(text)
  return '"' .. text:gsub('[%c"\\]', function(c)
    return string.format("\\u%04x", c:byte())
  end) .. '"'
end

-- Writes build/verapdf/results.json: the same results for the project
-- site. It goes out in verapdf-detailed-reports.zip next to the HTML
-- reports, and the pages workflow reads it from the latest release.
local function write_results_json(results, version)
  local docs = {}
  for _, r in ipairs(results) do
    local stem = r.pdf:gsub("^build/", ""):gsub("%.pdf$", "")
    docs[#docs + 1] = string.format(
      '    {"title": %s, "file": %s, "report": %s, "ok": %s, '
        .. '"passed_checks": %d, "failed_checks": %d, '
        .. '"passed_rules": %d, "failed_rules": %d, '
        .. '"passed_checks_text": %s, "failed_checks_text": %s}',
      json_string(pdf_title(r.pdf)), json_string(r.pdf), json_string(stem),
      tostring(r.ok), r.passed_checks, r.failed_checks, r.passed_rules,
      r.failed_rules, json_string(thousands(r.passed_checks)),
      json_string(thousands(r.failed_checks)))
  end
  write(reports_dir .. "/results.json", table.concat({
    "{",
    '  "release": ' .. json_string(release_name()) .. ",",
    '  "checked": ' .. json_string(today()) .. ",",
    '  "verapdf": ' .. json_string(version) .. ",",
    '  "documents": [',
    table.concat(docs, ",\n"),
    "  ]",
    "}",
    "",
  }, "\n"))
end

-- Writes and builds build/accessibility-report.pdf, a one-page report of
-- the results in plain words. It is tagged like the templates, so it gets
-- the same checks. Returns whether it built cleanly.
local function write_report(results, version)
  local rows = {}
  for _, r in ipairs(results) do
    rows[#rows + 1] = string.format("    %s & %s & %s & %s \\\\",
      tex_escape(pdf_title(r.pdf)), r.ok and "Yes" or "\\textbf{No}",
      thousands(r.passed_checks), thousands(r.failed_checks))
  end
  local all_ok = true
  for _, r in ipairs(results) do
    all_ok = all_ok and r.ok
  end
  local verdict = all_ok and
    "Every PDF below meets PDF/UA-2." or
    "Some PDFs below do not meet PDF/UA-2 yet. The detailed reports list "
      .. "the rules they break."
  local tex = table.concat({
    "\\DocumentMetadata{lang=en-US, pdfstandard=ua-2, tagging=on}",
    "\\documentclass[11pt]{article}",
    "\\usepackage[margin=1in]{geometry}",
    "\\usepackage{unicode-math}",
    "\\usepackage{booktabs}",
    "\\usepackage{hyperref}",
    "\\hypersetup{pdftitle={Accessibility report for the Boise State thesis "
      .. "template}}",
    "\\tagpdfsetup{table/header-rows={1}}",
    "\\pagestyle{empty}",
    "\\setlength{\\parindent}{0pt}",
    "\\setlength{\\parskip}{0.75em}",
    "\\begin{document}",
    "\\section*{Accessibility report}",
    "Boise State thesis and dissertation template, " .. tex_escape(release_name())
      .. ", checked " .. today() .. ".",
    "",
    "\\textbf{" .. verdict .. "}",
    "",
    "Each PDF was checked against PDF/UA-2 (ISO 14289-2), the accessibility "
      .. "standard for PDF files, with " .. tex_escape(version) .. ", the "
      .. "free checker from the PDF Association. A PDF that meets PDF/UA-2 "
      .. "works with screen readers and other assistive technology: its "
      .. "headings, lists, tables, figures, and reading order are marked so "
      .. "the software can follow them, and every figure has a text "
      .. "description.",
    "",
    "\\begin{tabular}{llrr}",
    "    \\toprule",
    "    Document & Meets PDF/UA-2 & Checks passed & Checks failed \\\\",
    "    \\midrule",
    table.concat(rows, "\n"),
    "    \\bottomrule",
    "\\end{tabular}",
    "",
    "A check is one test of one rule against one part of the PDF, so a "
      .. "longer document runs more checks. This report is a tagged PDF too, "
      .. "and it passed the same check.",
    "",
    "The file verapdf-detailed-reports.zip lists every rule veraPDF checked, "
      .. "for whoever maintains the template.",
    "\\end{document}",
    "",
  }, "\n")
  write("build/accessibility-report.tex", tex)
  if not build("build/accessibility-report.tex", "build") then
    return false
  end
  return check_log("build/accessibility-report.log")
end

-- Deletes a directory and everything in it.
local function remove_tree(path)
  if lfs.attributes(path, "mode") ~= "directory" then
    return
  end
  for entry in lfs.dir(path) do
    if entry ~= "." and entry ~= ".." then
      local full = path .. "/" .. entry
      if lfs.attributes(full, "mode") == "directory" then
        remove_tree(full)
      else
        os.remove(full)
      end
    end
  end
  lfs.rmdir(path)
end

local function package(pdfs)
  -- A release names the ZIP and its folder for the release, like
  -- bsu-thesis-template-2026.12.14, so students can tell which one they have.
  local name = "bsu-thesis-template"
  local tag = os.getenv("RELEASE_TAG")
  if tag and tag ~= "" then
    name = name .. "-" .. tag
  end
  local dir = "build/" .. name
  -- Start empty, so a file dropped from student_files does not linger.
  remove_tree(dir)
  for _, d in ipairs({ dir, dir .. "/.vscode", dir .. "/figures",
                       dir .. "/docs", dir .. "/scripts",
                       dir .. "/scripts/install" }) do
    lfs.mkdir(d)
  end
  for _, file in ipairs(student_files) do
    local text = read(file)
    -- The README links to the repository's releases and workflows with
    -- relative links, which only work on GitHub. In Actions, make them
    -- absolute for the repository that built the ZIP.
    local repo = os.getenv("GITHUB_REPOSITORY")
    if file == "README.md" and repo then
      text = text:gsub("%]%(%.%./%.%./", "](https://github.com/" .. repo .. "/")
    end
    write(dir .. "/" .. file, text)
  end
  for _, pdf in ipairs(pdfs) do
    write(dir .. "/" .. pdf, read(pdf))
  end
  os.remove("build/" .. name .. ".zip")
  -- zip on macOS and Linux; tar on Windows 10 and later writes ZIP files.
  if windows then
    return run("cd build && tar -a -c -f " .. name .. ".zip " .. name)
  end
  return run("cd build && zip -q -r " .. name .. ".zip " .. name)
end

local use_verapdf, make_package, make_reports = true, false, false
local use_l3build = true
for _, a in ipairs(arg) do
  if a == "--no-verapdf" then
    use_verapdf = false
  elseif a == "--no-l3build" then
    use_l3build = false
  elseif a == "--package" then
    make_package = true
  elseif a == "--reports" then
    make_reports = true
  else
    io.stderr:write("unknown option " .. a .. "\n")
    os.exit(2)
  end
end

lfs.mkdir("build")
local ok = lint()
-- The student ZIP has no tests, so skip them there.
if use_l3build and lfs.attributes("build.lua") and not run("l3build check") then
  print("l3build check failed. The differences are in build/l3build/test/*.diff."
    .. " If a change is intended, run l3build save NAME to accept it.")
  ok = false
end
local pdfs = {}

for _, t in ipairs(templates) do
  if build(t .. ".tex") then
    ok = check_log(t .. ".log") and ok
    pdfs[#pdfs + 1] = t .. ".pdf"
  else
    ok = false
  end
end

for _, v in ipairs(variants) do
  local text = read(v.from .. ".tex")
  for _, e in ipairs(v.edits) do
    text = replace(text, e[1], e[2])
  end
  local base = "build/" .. v.name
  -- Start each variant from scratch so stale latexmk records cannot make
  -- it skip a build whose PDF is gone.
  for file in lfs.dir("build") do
    if file:sub(1, #v.name + 1) == v.name .. "." or
        file:sub(1, #v.name + 1) == v.name .. "-" then
      os.remove("build/" .. file)
    end
  end
  write(base .. ".tex", text)
  if build(base .. ".tex", "build") then
    ok = check_log(base .. ".log") and ok
    pdfs[#pdfs + 1] = base .. ".pdf"
  else
    ok = false
  end
end

if use_verapdf then
  if make_reports then
    lfs.mkdir(reports_dir)
  end
  local results = {}
  for _, pdf in ipairs(pdfs) do
    local r = verapdf(pdf, make_reports)
    results[#results + 1] = r
    ok = r.ok and ok
  end
  step_summary(results)
  if make_reports then
    local version = verapdf_version()
    write_summary_md(results, version)
    write_results_json(results, version)
    if write_report(results, version) then
      ok = verapdf("build/accessibility-report.pdf", true).ok and ok
    else
      ok = false
    end
  end
end

if make_package then
  ok = package({ templates[1] .. ".pdf", templates[2] .. ".pdf" }) and ok
end

if not ok then
  print("check failed")
  os.exit(1)
end
print("check passed")
