# Build the templates and check that the PDFs are accessible.
#
#   make           build the PDFs
#   make check     build, then check the logs and validate PDF/UA-2
#   make figures   rebuild the example figure
#   make clean     remove build files

DOCS = bsu-thesis-dissertation-template bsu-proposal
PDFS = $(DOCS:=.pdf)
LOGS = $(DOCS:=.log)

.PHONY: all pdf check logs accessibility figures clean

all: pdf

pdf:
	latexmk -interaction=nonstopmode -halt-on-error $(DOCS:=.tex)

logs: pdf
	scripts/check-logs.sh $(LOGS)

accessibility: pdf
	scripts/check-pdfs.sh $(PDFS)

check: logs accessibility

figures:
	cd figures && lualatex -interaction=nonstopmode -halt-on-error points-by-team.tex
	rm -f figures/points-by-team.aux figures/points-by-team.log

clean:
	latexmk -C $(DOCS:=.tex)
	rm -f *.bbl *.run.xml
