# Shortcuts for macOS and Linux. On Windows, run the commands after the
# colons directly.
#
#   make           build the PDFs
#   make check     texlua scripts/check.lua (builds, checks logs, veraPDF)
#   make figures   rebuild the example figure
#   make clean     remove build files

DOCS = bsu-thesis-dissertation-template bsu-proposal

.PHONY: all pdf check figures clean

all: pdf

pdf:
	latexmk -interaction=nonstopmode -halt-on-error $(DOCS:=.tex)

check:
	texlua scripts/check.lua

figures:
	cd figures && lualatex -interaction=nonstopmode -halt-on-error points-by-team.tex
	rm -f figures/points-by-team.aux figures/points-by-team.log

clean:
	latexmk -C $(DOCS:=.tex)
	rm -rf build *.bbl *.run.xml *-luamml-mathml.html
