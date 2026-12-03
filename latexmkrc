# Build with LuaLaTeX, which the bsu-cs class needs for an accessible,
# tagged PDF. Overleaf reads this file too.
$pdf_mode = 4;
$bibtex_use = 2;
# latexmk -c also removes the MathML file LuaLaTeX writes for tagged math.
$clean_ext = '%R-luamml-mathml.html';
