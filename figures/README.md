# Figures

Put your figures here and include them with `\includegraphics`. The class
looks for them relative to your `.tex` file, so write the folder name:

```latex
\includegraphics[width=4in, alt={What the reader needs to know from the
  figure}]{figures/my-figure}
```

## Alt Text Is Required

Every image needs alternative text in the `alt` key. Screen readers read it
in place of the image, so say what the figure shows (the trend, the values,
the takeaway), not just what kind of figure it is. The build stops with an
error if you leave it out. For a purely decorative image, use `artifact`
instead of `alt` so screen readers skip it.

## File Types

- PDF for charts, plots, and diagrams. They stay sharp at any zoom.
- PNG for screenshots.
- JPG for photos.

## The Example Figure

`points-by-team.pdf` is the bar chart in the template's Figures chapter.
`points-by-team.tex` is its source, drawn with pgfplots. Rebuild it with
`make figures` (or run `lualatex points-by-team.tex` in this folder on
Windows). Once you remove the example figure from your `.tex` file, you can
delete both.
