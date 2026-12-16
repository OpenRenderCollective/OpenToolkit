# Live Preview and Render Settings

OpenToolkit's viewport starts in a fast 3D **Layout** mode and lets you toggle live path-traced rendering on demand using either **Remix** (Remix Plus / stock RTX Remix) or **OpenRemix**.

![Remix render settings dialog showing upscaler, quality preset, and viewport resolution controls](../assets/screenshots/render-settings.png)

## Switching Renderers and Toggling Preview

In the viewport toolbar:

- **Renderer dropdown:** Choose between **Remix** (Remix Plus or stock RTX Remix) and **OpenRemix**.
- **Render toggle:** Turn live path-traced rendering on or off at any time. Turning it off returns immediately to the lightweight Layout view while keeping all editing tools active.
- **Render settings button:** Opens the **Remix render settings** dialog (or OpenRemix settings when OpenRemix is selected).

## Render Settings Dialog

Settings configured here are saved per computer across projects:

- **Upscaler:** Choose `Automatic (DLSS / TAAU)` or a specific upscaler supported by the runtime.
- **Quality preset:** Select `Automatic` or a specific path-tracing quality tier.
- **Viewport resolution:** Pick a preset resolution (default `960 x 540`) or set custom **Width x height (pixels)**. Changing resolution restarts the viewport worker cleanly.
- Additional GPU options populate automatically once the active renderer starts.

<details markdown="1">
<summary>Technical details: Remix Plus capability probing and worker architecture</summary>

- When built with Remix Plus API headers (`REMIX_PLUS_INCLUDE_DIR`), the Remix renderer runs the `remix-renderer-plus` worker.
- On startup, the worker asks the runtime which material structs it reads, using `remixapi_QueryStructSupport`, and never sends a struct it answers 0 for. Older Remix Plus builds without that call are asked through the named `remixapi_Get*Version` exports; there the sprite sheet and texture transform structs, which have no version export, are sent unchecked.
- Any runtime option not recognized by the active runtime build is logged and skipped rather than halting render settings.
- Sprite sheet (emission-only animation) and texture transform structs are sent for both opaque and translucent materials; other material extensions are sent for opaque materials.
- If the runtime supports `remixapi_MaterialInfoOpenPbrEXT`, the worker sets `rtx.opaqueMaterial.energyConservingBsdf.mode = 2` ("All opaque materials") so the preview matches Remix Plus's default shading.

</details>
