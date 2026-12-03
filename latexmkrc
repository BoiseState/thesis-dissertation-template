# Build with LuaLaTeX, which the bsu-cs class needs for an accessible,
# tagged PDF. Overleaf reads this file too.
$pdf_mode = 4;
$bibtex_use = 2;
# Tagging numbers every structure in the PDF, and the numbers shift while
# the table of contents, lists, and references fill in, so a build from
# scratch takes more passes than latexmk's default limit of 5.
$max_repeat = 10;
# latexmk -c also removes the MathML file LuaLaTeX writes for tagged math.
$clean_ext = '%R-luamml-mathml.html';
