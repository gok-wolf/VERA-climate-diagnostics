# VERA Documentation Website

This directory contains the **Quarto** source files for the **Core VERA** documentation and tutorial website.

## Site structure

- `_quarto.yml` — Quarto project configuration, navigation bar and HTML/MathJax/lightbox settings.
- `styles.css` — Custom CSS styling for the site.
- `index.md` — Home page (Core VERA overview, four diagnostic questions, quick start and mind map).
- `workflow.md` — Three-stage Core VERA workflow and step-by-step visual formula path.
- `tutorial.md` — Illustrated *Sitta krueperi* worked example and 5-minute adaptation guide.
- `outputs.md` — Guide to the 17 Core rasters, 10 Core CSV tables and frequently asked questions.
- `reproducibility.md` — Frozen defaults, MD5 verification and archiving standards.
- `figures/` — Site banner, predictor inventory, Core VERA SVG diagrams (`vera_mind_map.svg`, `vera_formula_path_part1–3.svg`) and tutorial figures (`Figure_1.png`–`Figure_4.png`).

## Local preview and rendering

Run these commands from inside the `website/` directory (or pass `website` from the repository root):

```bash
# Live local preview
quarto preview

# Build the static site into _site/
quarto render
```

The rendered site is published to GitHub Pages via `.github/workflows/publish_pages.yml`.