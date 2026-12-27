> This project uses AI-generated code

# OpenToolkit

**A fast, lightweight, open-source mod editor for RTX Remix, supporting [Remix Plus](https://github.com/RemixProjGroup/dxvk-remix), [OpenRemix](https://github.com/OpenRenderCollective/OpenRemix), and stock [RTX Remix](https://github.com/NVIDIAGameWorks/dxvk-remix).**

OpenToolkit is a focused alternative to NVIDIA's [toolkit-remix](https://github.com/NVIDIAGameWorks/toolkit-remix). Built with a Godot 4 UI and a native C++ OpenUSD backend, it prioritizes fast startup, low bloat, clean USD authoring, and first-class support for both Windows and Linux.

![OpenToolkit workspace showing the 3D viewport, scene hierarchy, captures, layers, asset library, and material inspector](wiki/assets/screenshots/materials-inspector.png)

## What You Can Do

- **Edit captures and build USD mods:** Create projects from any Remix capture, switch between multiple captures in a folder, organize edits across nested `.usda` sublayers, and package finished mods for distribution.
- **Work in a responsive 3D viewport:** Inspect scenes in the lightweight Layout view or toggle live path-traced previews powered by **Remix Plus** or **OpenRemix** (including Remix Plus on Linux via Wine + Vulkan frame relay).
- **Place, transform, and replace assets:** Move, rotate, and scale with 3D gizmos or Blender-style keyboard shortcuts (`G`, `R`, `S`, axis locks `X`/`Y`/`Z`, `Shift+T` aim light, `Ctrl+T` place at cursor), snap to surfaces, and replace captured meshes or materials with one click.
- **Ingest models and textures with drag-and-drop:** Import `.usd`, `.usda`, `.usdc`, `.gltf`, `.glb`, `.fbx`, and `.obj` models (preserving second UV sets `primvars:st1`) plus `.png`, `.jpg`, `.tga`, `.exr`, `.hdr`, and `.dds` textures into a searchable Asset Library with auto-generated thumbnails.
- **Author full PBR and Remix Plus materials:** Edit AperturePBR Opaque and Translucent materials alongside Remix Plus extensions: Energy-Conserving BSDF (OpenPBR), clear coat, pearlescent tint, fuzz, dielectric specular, specular occlusion, texture transforms, emission-only sprite sheets, DLSS control masks, and all 25 Remix mesh categories.
- **Design lighting with fog/haze and gobo controls:** Spawn Sphere, Spot, Rect, Disk, Cylinder, Distant, and Dome lights with live 3D guides, parent them to captured meshes, control volumetric fog/haze visibility (`inputs:volumetric_radiance_scale`), and author sphere-light gobos.
- **Add fire, smoke, and steam:** Place simulated fluid effects on any captured mesh, with live preview in the OpenRemix viewport (OpenRemix only).
- **Build Remix Logic graphs visually:** Edit OmniGraph logic networks in the built-in **Logic** tab with all 80 Remix Plus components, autocomplete for the runtime's 1,785 options and its game values, inline value editors, frames, undo/redo, and live validation.
- **Live-link to a running game:** Link your project directly to a game's `rtx-remix/mods` folder so edits, undo, and redo hot-reload in game automatically without overwriting existing mods.

## Supported Runtimes

| Runtime | Mod Authoring | Live Viewport Preview | Notes |
| --- | --- | --- | --- |
| **[Remix Plus](https://github.com/RemixProjGroup/dxvk-remix)** | Full (checked against `dev` `1ee4a2c`, API 1.12) | Windows & Linux (via Wine + Vulkan frame relay) | Automatic runtime capability probing (`QueryStructSupport`); Energy-Conserving BSDF / OpenPBR mode 2 by default |
| **[OpenRemix](https://github.com/OpenRenderCollective/OpenRemix)** | Full | Windows & Linux (native) | Fast native preview without Wine |
| **Stock RTX Remix** | Core features (AperturePBR, lights, categories, standard Logic) | Linux (built via `bootstrap.py remix`) | Remix Plus-only material fields and Logic components are dimmed in the inspector and ignored by stock Remix, while staying editable for Remix Plus targets |

## Documentation & Wiki

Full guides with step-by-step screenshots for every panel and tool live in the **[OpenToolkit Wiki](https://openrendercollective.github.io/OpenToolkit/)** (source in [`wiki/`](wiki/)):

- **Getting Started:** [Install & Build](wiki/getting-started/install-and-build.md) · [Workspace Tour](wiki/getting-started/workspace-tour.md) · [Projects, Captures & Layers](wiki/getting-started/projects-captures-layers.md)
- **Authoring Guides:** [Viewport & Transforms](wiki/guides/viewport-and-transforms.md) · [Asset Library & Ingestion](wiki/guides/assets-and-ingestion.md) · [Materials & Remix Plus](wiki/guides/materials.md) · [Meshes & Remix Categories](wiki/guides/meshes-and-categories.md) · [Lights, Fog & Gobos](wiki/guides/lights.md) · [Fire, Smoke & Steam](wiki/guides/fire-smoke-steam.md) · [Remix Logic Editor](wiki/guides/remix-logic.md)
- **Preview & Workflow:** [Live Preview & Render Settings](wiki/guides/live-preview.md) · [Game Link (Hot Reload)](wiki/guides/game-link.md) · [Remix Plus on Linux](wiki/guides/remix-plus-linux.md)
- **Developers:** [Architecture & Native Backend](wiki/developers/architecture.md) · [Building from Source](wiki/developers/building.md) · [Testing & Golden Checks](wiki/developers/testing.md) · [Writing Docs](wiki/contributing-docs.md)

## Quick Start (Build from Source)

OpenToolkit ships a single Python bootstrap script (`scripts/bootstrap.py`) that fetches dependencies, builds the native OpenUSD extension, and launches the editor.

### Standard build (OpenRemix viewport, Windows and Linux)

```sh
python scripts/bootstrap.py deps
python scripts/bootstrap.py godot
python scripts/bootstrap.py editor
python scripts/bootstrap.py openremix
python scripts/bootstrap.py run
```

### With Remix Plus viewport on Linux

```sh
export DXVK_XWIN_ROOT=/path/to/xwin-sdk
python scripts/bootstrap.py remix-plus --remix-plus-source /path/to/built/dxvk-remix
python scripts/bootstrap.py run
```

For requirements, the stock RTX Remix runtime build, and portable packaging (`bootstrap.py portable`), see [Install & Build](wiki/getting-started/install-and-build.md) and [Building from Source](wiki/developers/building.md).

## Compatibility & Project Notes

- **Non-destructive USD saves:** Layers opened with Windows CRLF line endings are saved back with CRLF so diffs contain only your edits. New layers use LF.
- **Renderer-aware inspector:** Fields that only take effect in game (such as Remix Flags or game-only Remix Plus options) are clearly dimmed with explanatory tooltips, and remain editable because mods are authored for the game's runtime.
- **Not an NVIDIA product:** OpenToolkit is an independent community project under [OpenRenderCollective](https://github.com/OpenRenderCollective) and is not affiliated with, endorsed by, or supported by NVIDIA.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for recent additions and runtime alignment notes.
