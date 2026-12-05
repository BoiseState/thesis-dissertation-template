-- l3build settings for the class's regression tests.
--
--   l3build check          run the tests in testfiles/
--   l3build save NAME      accept NAME's new output as correct
--
-- Each test prints values the class sets (margins, heading drop, option
-- results, citation punctuation, and so on) and l3build compares the log
-- with the saved .tlg file. scripts/check.lua runs these first.

module = "bsu-cs"

sourcefiles = { "bsu-cs.cls", "bsu-chicago.bst" }
installfiles = sourcefiles
-- The class needs LuaLaTeX.
checkengines = { "luatex" }
stdengine = "luatex"
checkformat = "latex"
-- Keep l3build's files apart from the variants and ZIP check.lua puts in
-- build/.
builddir = "build/l3build"
distribdir = builddir .. "/distrib"
localdir = builddir .. "/local"
resultdir = builddir .. "/result"
testdir = builddir .. "/test"
typesetdir = builddir .. "/doc"
unpackdir = builddir .. "/unpacked"
