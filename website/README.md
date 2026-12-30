# VERA Documentation Website

This directory contains the **Quarto** source files for the **Core VERA** documentation and tutorial website.

## Site structure

- `_quarto.yml` — Quarto project configuration, navigation bar and HTML/MathJax/lightbox settings.
- `styles.css` — Fonts, sizes and colours of the whole site. The text size is set in one place, at the top of the file.
- `index.md` — Home page: what VERA is, why we do it, the four questions, the mind map and a quick start.
- `workflow.md` — The four stages of a run, and the calculation in ten small steps with examples and formulas.
- `tutorial.md` — Illustrated *Sitta krueperi* example in simple words: what we do, why we do it, and how to read every map.
- `outputs.md` — Guide to the 17 Core rasters and 10 Core CSV tables, with frequently asked questions.
- `reproducibility.md` — Fixed settings, fingerprints (MD5), run records, tests with other values and archiving.
- `figures/` — All the pictures of the site:
  - `vera-brand-banner.png`, `vera-predictor-inventory.png` and `vera_mind_map.svg`;
  - `home_mean_vrs.png` — the example map on the home page (map (a) of `Figure_1.png`);
  - `vera_workflow_path.svg` — the way from the records to the maps (Workflow page);
  - `vera_formula_path_part1.svg` to `part3.svg` — the three formula sheets (Workflow page);
  - `occurrence_map.png` and `Figure_1.png` to `Figure_4.png` — the tutorial figures.

## Local preview and rendering

Run these commands from inside the `website/` directory (or pass `website` from the repository root):

```bash
# Live local preview
quarto preview

# Build the static site into docs/ at the repository root
quarto render
```

The rendered site is published to GitHub Pages via `.github/workflows/publish_pages.yml`. A push to `main` that changes a file in `website/` starts it.
