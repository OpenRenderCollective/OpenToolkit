# Architecture and USD Backend

OpenToolkit separates UI responsiveness, USD document authoring, and path-traced rendering into three clean layers.

## Component Overview

| Layer | Location | Responsibility |
| --- | --- | --- |
| **Godot 4 UI** | `app/main.tscn`, `app/scripts/*.gd` | Studio theme, Layout 3D viewport, transform gizmos, Scene/Capture/Layer trees, Asset Library, Properties inspector, Remix Logic canvas, Render Settings & Game Link dialogs |
| **Native C++ GDExtension** | `native/godot_extension.cpp`, `native/document.cpp`, `native/authoring.cpp`, `native/usd_authoring.cpp`, `native/ingestion.cpp`, `native/logic.cpp` | OpenUSD stage management, undo/redo transactions, asset ingestion, Remix Logic validation/editing, scene JSON serialization |
| **Renderer Workers** | `native/renderer_main.cpp`, `native/openremix/`, `native/frame_relay_layer.cpp` | Out-of-process path-traced rendering for Remix Plus (`remix-renderer-plus`), stock RTX Remix (`remix-renderer`), and OpenRemix, sharing Vulkan frames with Godot via `native/shared_frame.h` |

## USD Authoring & Line Endings

- All document mutations go through structured JSON ops executed by `RemixDocument` (`native/document.cpp`), sharing a single transaction/undo stack.
- **CRLF preservation:** OpenUSD writes `.usda` text with LF line endings. When OpenToolkit loads a layer stored with CRLF line endings (as written by RTX Remix Toolkit on Windows), `native/usda_text.cpp` saves both the working file and its packaged copy back with CRLF so diffs contain only actual edits. New layers use LF. Raw carriage returns inside multi-line strings serialize as `\r`, which reads back identically.
- **Remix Logic isolation:** Logic ops report `scene_update: "logic"`, allowing the UI to refresh only the Logic canvas without triggering a full 3D scene rebuild or viewport redraw.

## Header-Agnostic Remix Plus Structs

`native/remix_plus_materials.h` mirrors Remix Plus's material extension structs and looks up runtime version exports by name, so OpenToolkit builds cleanly against any Remix Plus header version. When newer headers declare those structs, CMake defines:

- `REMIX_PLUS_HEADER_MATERIAL_EXTS` (texture transform, clear coat, sprite sheet, second UV set, detail layers)
- `REMIX_PLUS_HEADER_SKY_LIT_PARTICLE`
- `REMIX_PLUS_HEADER_OPEN_PBR`

Struct layouts are verified against the runtime headers at compile time via `static_assert`.
