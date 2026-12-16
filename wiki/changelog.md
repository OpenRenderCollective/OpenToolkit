# Changelog

The full repository changelog lives in [`CHANGELOG.md`](https://github.com/OpenRenderCollective/OpenToolkit/blob/master/CHANGELOG.md) at the root of the repository.

## Recent Highlights (Unreleased)

Checked against Remix Plus (`RemixProjGroup/dxvk-remix`) `dev` at `1ee4a2c` (Remix API 1.12):

- **Remix Plus materials:** Energy-Conserving BSDF (OpenPBR) inputs, clear coat and pearlescent tint, dielectric specular and specular occlusion, detail layers (previewed in the viewport; in game the runtime reads them only from a plugin's API call), sky-lit particles, emission-only sprite sheets and texture transforms on glass/water, and updated thin-walled transmission and SCCR displacement tooltips.
- **Remix Plus on Linux:** Embedded Windows worker under Wine with the `VK_LAYER_OPENTOOLKIT_frame_relay` Vulkan layer and `bootstrap.py remix-plus`.
- **Meshes & lights:** Second UV set (`primvars:st1`), sphere-light gobos (24 attributes), all 25 Remix categories, Remix Flags, and volumetric fog/haze controls (`inputs:volumetric_radiance_scale`) on lights.
- **Remix Logic:** Visual Logic tab with 80 components, autocomplete for the runtime's 1,785 options and its game values, live validation, frames, and shared undo/redo.
- **Workflow & quality:** Preserved CRLF line endings on save, golden USD/scene regression checks, and `remix_plus_submission_tests`.
