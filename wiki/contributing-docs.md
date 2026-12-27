# Writing the Docs

This wiki is built with [MkDocs](https://www.mkdocs.org/) and [Material for MkDocs](https://squidfunk.github.io/mkdocs-material/), following the same structure and GitHub Pages workflow as the [Remix Plus wiki](https://remixprojgroup.github.io/dxvk-remix/dev/).

## Previewing Locally

Install the pinned documentation dependencies and start the live-reloading server:

```sh
pip install -r wiki/requirements.txt
mkdocs serve
```

Then open `http://127.0.0.1:8000` in your browser.

## Strict Build Validation

Pull requests run `mkdocs build --strict --site-dir site` in `.github/workflows/pages.yml`. Run the same command locally before opening a PR to catch broken links, missing anchors, or pages left out of `nav:` in `mkdocs.yml`:

```sh
mkdocs build --strict --site-dir site
```

## Screenshot Guidelines

- Store screenshots in `wiki/assets/screenshots/` as clean PNGs captured at `1440x900`.
- Prefer real OpenToolkit UI captures (via headless Godot + `xvfb-run` or a clean desktop window) showing actual loaded fixtures rather than empty panels.
- Inspect every captured image before committing to confirm crisp text, zero overlapping widgets, and accurate labels.

## Style Conventions

- Lead every user-facing page with plain English and scannable sections.
- Tuck low-level implementation details (C++ struct layouts, manual compiler flags, Vulkan layer internals) into collapsible `<details>` blocks so modders can scan quickly while developers still have the full reference.
- Never claim an in-game-only or API-only feature previews in the viewport unless verified.
