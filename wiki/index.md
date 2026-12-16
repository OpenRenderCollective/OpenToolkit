---
hide:
  - navigation
---

# OpenToolkit

**A fast, lightweight, open-source mod editor for RTX Remix, built for [Remix Plus](https://github.com/RemixProjGroup/dxvk-remix), [OpenRemix](https://github.com/OpenRenderCollective/OpenRemix), and stock [RTX Remix](https://github.com/NVIDIAGameWorks/dxvk-remix).**

OpenToolkit is a focused alternative to NVIDIA's [toolkit-remix](https://github.com/NVIDIAGameWorks/toolkit-remix). It combines a responsive Godot 4 interface with a native C++ OpenUSD backend so modders can open captures, author PBR materials and lights, build Remix Logic graphs, and hot-reload directly into running games on Windows and Linux.

!!! warning "Not an NVIDIA product"
    OpenToolkit is an independent community project under [OpenRenderCollective](https://github.com/OpenRenderCollective) and is not affiliated with, endorsed by, or supported by NVIDIA. NVIDIA, RTX, and DLSS are trademarks of NVIDIA Corporation. Please report OpenToolkit bugs in [this repository's issue tracker](https://github.com/OpenRenderCollective/OpenToolkit/issues).

![OpenToolkit workspace overview](assets/screenshots/materials-inspector.png)

## Who this wiki is for

<div class="grid cards" markdown>

-   **Getting Started**

    ---

    Install or build OpenToolkit, tour the workspace, and create your first project from a Remix capture.

    [Start here](getting-started/index.md)

-   **Authoring Guides**

    ---

    Master the 3D viewport, asset ingestion, PBR and Remix Plus materials, lights, Remix Logic graphs, and Game Link.

    [Browse guides](guides/index.md)

-   **Linux & Live Preview**

    ---

    Preview scenes live with OpenRemix or run the Remix Plus path-traced viewport on Linux via Wine + Vulkan frame relay.

    [Preview guides](guides/live-preview.md)

-   **Developers**

    ---

    Explore the Godot + C++ OpenUSD architecture, build from source, run golden/headless tests, and contribute docs.

    [Developer docs](developers/index.md)

</div>

## Key highlights

- **No bloat, fast startup:** Opens USD captures and mod layers quickly without heavyweight framework overhead.
- **First-class Remix Plus support:** Authors Energy-Conserving BSDF (OpenPBR), clear coat, pearlescent tint, fuzz, dielectric specular, specular occlusion, detail layers, texture transforms, emission-only sprite sheets, DLSS control masks, sky-lit particles, sphere-light gobos, and all 80 Remix Logic components.
- **Renderer-aware inspector:** Clearly dims fields not shown by the active preview renderer (or shown in game only) while keeping them editable for your target runtime.
- **Safe USD editing:** Preserves existing CRLF line endings on Windows-authored layers so diffs contain only your changes.
