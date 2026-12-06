-- Cut a release named for today's date.
--
--   texlua scripts/release.lua            release
--   texlua scripts/release.lua --dry-run  show what it would do
--   texlua scripts/release.lua --ci       stamp, commit, and tag only
--
-- Releases are named by date, like 2026.12.03. A second release on the same
-- day gets a number after the date (2026.12.03.2). The script:
--
--   1. checks that you are on the default branch, with no changes, and up
--      to date with origin
--   2. puts the date in the \ProvidesClass line of bsu-cs.cls
--   3. runs the full check (scripts/check.lua)
--   4. commits, tags, and pushes the commit and the tag
--
-- Pushing the tag starts .github/workflows/release.yml, which builds
-- everything again and publishes the GitHub Release.
--
-- --ci is for the Run workflow button on release.yml. It does steps 1 and 2,
-- commits, and tags, then writes the tag to $GITHUB_OUTPUT. The workflow
-- runs the check, pushes, and publishes, because a tag pushed from a
-- workflow does not start other workflows.

local dry_run, ci = false, false
for _, a in ipairs(arg) do
  if a == "--dry-run" then
    dry_run = true
  elseif a == "--ci" then
    ci = true
  else
    io.stderr:write("unknown option " .. a .. "\n")
    os.exit(2)
  end
end

local function fail(message)
  io.stderr:write("release: " .. message .. "\n")
  os.exit(1)
end

local function capture(cmd)
  local pipe = assert(io.popen(cmd))
  local out = pipe:read("a")
  pipe:close()
  return (out:gsub("%s+$", ""))
end

-- Runs a command. If it fails, runs on_fail (if given) and stops.
local function run(cmd, on_fail)
  print("> " .. cmd)
  if dry_run then
    return
  end
  local ok = os.execute(cmd)
  if not (ok == true or ok == 0) then
    if on_fail then
      on_fail()
    end
    fail("command failed: " .. cmd)
  end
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

-- 1. Default branch, clean, and up to date.
local head = capture("git symbolic-ref --short refs/remotes/origin/HEAD")
local default = head:match("^origin/(.+)$")
if not default then
  fail("cannot find origin's default branch; run git remote set-head origin --auto")
end
local branch = capture("git rev-parse --abbrev-ref HEAD")
if branch ~= default then
  fail("switch to " .. default .. " first (you are on " .. branch .. ")")
end
if capture("git status --porcelain") ~= "" then
  fail("commit or stash your changes first")
end
-- Fetching changes nothing here, so do it even in a dry run.
print("> git fetch --tags origin")
if not os.execute("git fetch --tags origin") then
  fail("git fetch failed")
end
if capture("git rev-parse HEAD") ~= capture("git rev-parse origin/" .. default) then
  fail(default .. " differs from origin/" .. default .. "; pull or push first")
end

-- Pick the tag: today's date, plus .2, .3, ... if that tag exists.
local today = os.date("%Y.%m.%d")
local tag = today
local n = 1
while capture("git tag --list " .. tag) ~= "" do
  n = n + 1
  tag = today .. "." .. n
end
print("Releasing " .. tag)

-- 2. Date and version in the class.
local cls = read("bsu-cs.cls")
local line = "\\ProvidesClass{bsu-cs}[" .. os.date("%Y/%m/%d") .. " v" .. tag
  .. " Boise State thesis and dissertation class]"
local updated, count = cls:gsub("\\ProvidesClass{bsu%-cs}%[[^\n]*%]", function()
  return line
end)
if count ~= 1 then
  fail("cannot find the \\ProvidesClass line in bsu-cs.cls")
end
print(line)
if not dry_run then
  write("bsu-cs.cls", updated)
end

if ci then
  run("git commit -q -m \"Release " .. tag .. "\" bsu-cs.cls")
  run("git tag -a " .. tag .. " -m \"Release " .. tag .. "\"")
  local output = os.getenv("GITHUB_OUTPUT")
  if output and not dry_run then
    local f = assert(io.open(output, "a"))
    f:write("tag=" .. tag .. "\n")
    f:close()
  end
  os.exit(0)
end

-- 3. Check everything before anything leaves this computer.
-- If it fails, put the class back so the next try starts clean.
run("texlua scripts/check.lua", function()
  os.execute("git checkout -- bsu-cs.cls")
  print("The check failed, so bsu-cs.cls was restored. Fix the problem and run again.")
end)

-- 4. Commit, tag, and push. The check just passed, so skip the pre-push
-- hook rather than run it twice.
run("git commit -q -m \"Release " .. tag .. "\" bsu-cs.cls")
run("git tag -a " .. tag .. " -m \"Release " .. tag .. "\"")
-- If a push fails, the commit and tag exist only here. Pull or fix the
-- problem, then push both by hand, or undo them to start over.
local function push_failed()
  print("The push failed. The release commit and tag exist only on this")
  print("computer. Either fix the problem and run:")
  print("  git push origin " .. default .. " && git push origin " .. tag)
  print("or undo them and start over:")
  print("  git tag -d " .. tag .. " && git reset --hard origin/" .. default)
end
run("git push --no-verify origin " .. default, push_failed)
run("git push --no-verify origin " .. tag, push_failed)

if dry_run then
  print("Dry run: nothing was changed, committed, or pushed.")
else
  print("Pushed " .. tag .. ". The release workflow publishes it in a few minutes.")
end
