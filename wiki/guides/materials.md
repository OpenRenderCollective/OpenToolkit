# Materials and Remix Plus

Selecting a material (or a mesh, which automatically resolves its bound material) opens the full PBR and Remix Plus material editor in the **PROPERTIES** panel.

![Material inspector showing base AperturePBR controls](../assets/screenshots/materials-inspector.png)

## Surface Models and Defaults

Switch **Surface model** between **Opaque** (`AperturePBR_Opacity`) and **Translucent** (`AperturePBR_Translucent` for glass and water).

- **Renderer-aware dimming:** Fields the active preview renderer does not display (or that only take effect in game, such as Remix Flags) are dimmed with an explanatory tooltip. They remain fully editable because mods are authored for the game's runtime.
- **Runtime defaults:** Material inputs left unset by a mod display with RTX Remix's runtime defaults (`rtx_material_data.h`, matching both stock RTX Remix and Remix Plus), rather than raw MDL defaults:
  - Albedo: `0.2`
  - Emissive color: `(1.0, 0.1, 0.1)`
  - Thin-wall thickness: `0.001` (used by the runtime even though `AperturePBR_Translucent.mdl` lists `1.0`)
  - Clear coat roughness: `0.05`
- **Reset buttons:** Every field has a reset icon on the right to clear your override and fall back to the captured or default value.

## Remix Plus Material Extensions

Scrolling down the Material Inspector exposes Animation (sprite sheets), Texture Transform, Clear Coat, Energy-Conserving BSDF (OpenPBR), Fuzz, Dielectric Specular, Specular Occlusion, Detail Layers, and Remix Flags.

![Material inspector scrolled to Animation, Texture Transform, and Clear Coat sections](../assets/screenshots/materials-openpbr.png)

The table below lists every Remix Plus feature OpenToolkit authors (checked against Remix Plus `dev` at `1ee4a2c`, Remix API 1.12), where it previews in the viewport, and how it behaves in game:

| Feature | What OpenToolkit writes | Viewport (Remix Plus worker) | In game |
| --- | --- | --- | --- |
| **Albedo tint, spec/gloss, texture transform, emission-only sprite sheets, DLSS control mask** | `inputs:albedo_tint`, `inputs:roughness_encoding`, `inputs:specular_metal_*`, `inputs:texture_*`, `inputs:enable_emission_animated_only`, `inputs:*dlss_control_mask*` | Shown (texture transform and emission-only sprite sheets work on glass/water too) | Yes |
| **Clear coat and pearlescent tint** | `inputs:clear_coat_weight`, `_roughness`, `inputs:pearlescent_color`, `_weight`, `_exponent` (opaque) | Sent as `remixapi_MaterialInfoOpaqueClearCoatEXT` | Yes (both legacy and energy-conserving BSDF; unset coat roughness is `0.05`) |
| **Energy-Conserving BSDF (OpenPBR)** | `inputs:bsdf_model` (`0` or `1`); `inputs:base_diffuse_roughness`, `inputs:specular_weight`, `inputs:specular_ior`, `inputs:specular_color` (also F82 metal tint); `inputs:clear_coat_color`, `_ior`, `_darkening`, `_roughness_ramp_min/_max`, `_weight_texture`, `_weight_texture_channel`; `inputs:fuzz_weight`, `_roughness`, `_color`; `inputs:thin_film_ior` (opaque) | Sent as `remixapi_MaterialInfoOpenPbrEXT` (API 1.12) where supported, all except coat weight map | Where the energy-conserving BSDF shades the material (`rtx.opaqueMaterial.energyConservingBsdf.mode = 2` by default = all opaque materials; `1` = opt-in via `bsdf_model`; `0` = legacy) |
| **Thin-walled transmission** | `inputs:subsurface_measurement_distance` `<= 0.05` with single scattering albedo and its map | Shown | Under the energy-conserving BSDF (default for all opaque materials), replaces the legacy thin-opaque model |
| **Dielectric specular and specular occlusion** | `inputs:dielectric_specular`, `inputs:dielectric_specular_direct_only`, `inputs:specular_occlusion_constant`, `_strength` (opaque) | Not shown yet (in game only) | Active while `rtx.hostImport.enableMaterialDielectricSpecular` (and `...DirectOnly`) or `rtx.specularOcclusion.enable` is on |
| **Detail layers** | `inputs:detail_normal_texture`, `_strength`, `_texcoord_scale`; `inputs:layer_mask_texture`, `_channel`, `_strength`; `inputs:layer_albedo`, `_roughness`, `_metallic`, `_texcoord_scale`; `inputs:detail_normal_vertex_weight` (+ `_channel`), `inputs:layer_mask_vertex_threshold` (+ `_channel`), `inputs:layer_mask_edge_width` (opaque) | Sent as `remixapi_MaterialInfoOpaqueDetailLayersEXT` (rev 1) + weights struct (rev 2) | **API only** (dimmed in inspector): runtime currently reads detail layers from a game plugin's API call only; USD names are proposed for future mod reading |
| **Sky-lit particles** | `inputs:sky_lit_particle` | Sent as `remixapi_MaterialInfoOpaqueSkyLitParticleEXT` where supported | Yes (older builds safely ignore it) |
| **SCCR displacement in world units** | `inputs:displace_in`, `inputs:displace_out` | Shown | Under `rtx.displacement.enableWorldUnitDepth`, interpreted as world units scaled by `rtx.displacement.referenceWorldUnitsPerUv` |
| **Remix Flags** | Ignore Material, Preload Textures | In game only (dimmed in inspector) | Yes (stock RTX Remix and Remix Plus) |

<details markdown="1">
<summary>Technical details: Energy-Conserving BSDF mode in the viewport</summary>

When the Remix Plus runtime reports support for `remixapi_MaterialInfoOpenPbrEXT`, OpenToolkit's `remix-renderer-plus` worker sets `rtx.opaqueMaterial.energyConservingBsdf.mode` to `2` ("All opaque materials"), matching the runtime's default so every opaque material previews its OpenPBR inputs accurately. Note that if your game project's `rtx.conf` explicitly sets mode `0` (Legacy) or `1` (Opt-in only), materials staying on the legacy BSDF will look different in game than in the viewport.

</details>
