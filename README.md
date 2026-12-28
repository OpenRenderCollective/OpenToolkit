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
- **Add fire, smoke, and steam:** Place simulated fluid effects on any captured mesh, with live preview in the viewport (OpenRemix and Remix Plus).
- **Build Remix Logic graphs visually:** Edit OmniGraph logic networks in the built-in **Logic** tab with all 80 Remix Plus components, autocomplete for the runtime's 1,785 options and its game values, inline value editors, frames, undo/redo, and live validation.
- **Live-link to a running game:** Link your project directly to a game's `rtx-remix/mods` folder so edits, undo, and redo hot-reload in game automatically without overwriting existing mods.

## Supported Runtimes

| Runtime | Mod Authoring | Live Viewport Preview | Notes |
| --- | --- | --- | --- |
| Albedo tint, spec/gloss, texture transform, emission-only sprite sheets, DLSS control mask | `inputs:albedo_tint`, `inputs:roughness_encoding`, `inputs:specular_metal_*`, `inputs:texture_*`, `inputs:enable_emission_animated_only`, `inputs:*dlss_control_mask*` | Shown | Yes |
| Clear coat and pearlescent tint | `inputs:clear_coat_weight/_roughness`, `inputs:pearlescent_color/_weight/_exponent` (opaque materials) | Sent as `remixapi_MaterialInfoOpaqueClearCoatEXT` | Yes, with the legacy BSDF and the energy-conserving one. An unset coat roughness is 0.05 |
| Energy-conserving BSDF: per-material opt-in and OpenPBR inputs | `inputs:bsdf_model` (`int`, 0 or 1); `inputs:base_diffuse_roughness`, `inputs:specular_weight`, `inputs:specular_ior` (`float`), `inputs:specular_color` (`color3f`, also the F82 metal tint); the coat's `inputs:clear_coat_color` (`color3f`), `_ior`, `_darkening`, `_roughness_ramp_min/_max` (`float`), `_weight_texture` (asset) and `_weight_texture_channel` (`int`); `inputs:fuzz_weight`, `_roughness` (`float`), `inputs:fuzz_color` (`color3f`); `inputs:thin_film_ior` (`float`). Opaque materials | Sent as `remixapi_MaterialInfoOpenPbrEXT` (API 1.12) where the runtime reports it, all but the coat weight map (the API takes it only as a texture made through `CreateTexture`) | Where the energy-conserving BSDF shades the material: the runtime's `rtx.opaqueMaterial.energyConservingBsdf.mode` is 2 by default, every opaque material; at 1 only materials with `bsdf_model` 1 use it, and a project that sets 0 (Legacy) keeps the legacy look. Names, USD types, ranges and defaults are the runtime's |
| Thin-walled transmission | Nothing new: `inputs:subsurface_measurement_distance` at 0.05 or less, with the single scattering albedo and its map | As before | Where the energy-conserving BSDF shades the material (every opaque material by default), it replaces the legacy thin-opaque model; the tooltip says so |
| Dielectric specular and specular occlusion | `inputs:dielectric_specular`, `inputs:dielectric_specular_direct_only`, `inputs:specular_occlusion_constant/_strength/_texture` (opaque materials) | Not shown (the worker does not send their API structs yet) | While `rtx.hostImport.enableMaterialDielectricSpecular` (and `...DirectOnly`) or `rtx.specularOcclusion.enable` is on |
| Second texture coordinate set | `primvars:st1` (`texCoord2f[]`) on a mesh. Model import (FBX, glTF, OBJ) writes a model's second UV channel there; captured and ingested USD meshes keep theirs, through save and packaging | Sent as `remixapi_MeshInfoSecondaryTexcoordEXT` where `remixapi_GetSecondaryTexcoordVersion` is 1 or more | Not yet: the game reads one set per mesh, the first of `primvars:st`, `uv`, `st0`, `st1`, `st2`, `UVMap` (`usd_mesh_importer.cpp`); `st1` beside `st` is ignored. The viewport picks the first set the same way, so a mesh whose first set is `st1` shows no second set |
| Detail layers: a detail normal map and a masked layer on the second set, with vertex colour weights | `inputs:detail_normal_texture`, `_strength`, `_texcoord_scale`; `inputs:layer_mask_texture`, `_channel`, `_strength`; `inputs:layer_albedo`, `_roughness`, `_metallic`, `_texcoord_scale`; `inputs:detail_normal_vertex_weight` (+ `_channel`), `inputs:layer_mask_vertex_threshold` (+ `_channel`), `inputs:layer_mask_edge_width` (opaque materials) | Sent as `remixapi_MaterialInfoOpaqueDetailLayersEXT` (revision 1) and its weights struct (revision 2) | Not yet: the runtime takes detail layers from a plugin's API call only. The inputs are the API's fields in USD spelling, proposed for when it reads them |
| Hide texture repetition (hex tiling) | `remix_category:hex_tiling` (`bool`) on a mesh. The same checkbox on a material writes it on every mesh of the project and its capture that uses the material; meshes only other captures have are not tagged. To tag a texture wherever it appears, add it to `rtx.hexTilingTextures` in the runtime's own menu | Sent as instance category bit 30. The game's `rtx.hexTilingTextures` list is applied too | With Remix Plus API 1.13 or newer; older builds ignore it |
| Sky-lit particles | `inputs:sky_lit_particle` | Sent as `remixapi_MaterialInfoOpaqueSkyLitParticleEXT` where the runtime has it | Yes; older builds read it and do nothing |
| Light gobos | `inputs:shaping:gobo:*` (all 24 attributes of the runtime's `LightGobos.md`) on a sphere light; the first one applies the light's shaping without narrowing it | Not shown: `remixapi_LightInfoGoboEXT` (API 1.8) takes the texture as a hash, which the worker does not upload yet | Yes |
| SCCR displacement in world units | Nothing new: `inputs:displace_in/_out` | As before | Under `rtx.displacement.enableWorldUnitDepth` the runtime reads them as world units (scaled by `rtx.displacement.referenceWorldUnitsPerUv`); the tooltips say so |

The Remix Logic catalogue (`app/logic/catalogue`) is the runtime's from Remix Plus `dev` at `1ee4a2c`, with all 1785
options. In the Logic tab, an Rtx Option component's option name completes from the options of its type (a write
leaves out those the runtime refuses to write), and a Game Value component's key from the keys of its type: type
words of the name, pick from the list.

The worker builds against the headers of any Remix Plus build. Remix Plus's own material structs are laid out in
`native/remix_plus_materials.h` (and the version exports are looked up by name), so headers that lack them still
build. When the headers declare them, CMake defines `REMIX_PLUS_HEADER_MATERIAL_EXTS` (texture transform, clear coat,
sprite sheet, second texture coordinate set, detail layers), `REMIX_PLUS_HEADER_SKY_LIT_PARTICLE` and
`REMIX_PLUS_HEADER_OPEN_PBR`, and the layouts are checked against the headers' at compile time.

Remix Plus's API headers include `windows.h`, so `remix-renderer-plus` and `remix_plus_submission_tests` are Windows
programs: on other systems CMake warns and skips them. On Linux they cross-build with clang-cl and an
[xwin](https://github.com/Jake-Shadle/xwin) Windows SDK, as the runtime's own Linux builds do (its
`scripts-common/xwin/clang-cl` wrapper sets the SDK paths from `DXVK_XWIN_ROOT`), and the tests run under Wine.
`python scripts/bootstrap.py remix-plus --remix-plus-source <dxvk-remix>` does this on Linux (next section); by hand:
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
