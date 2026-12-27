# Lights, Fog, and Gobos

OpenToolkit supports authoring all seven RTX Remix light types with live 3D guides in the viewport, mesh attachment, volumetric fog/haze controls, and Remix Plus sphere-light gobos.

![SphereLight selected in viewport with 3D guide and Light Properties inspector](../assets/screenshots/lights-inspector.png)

## Spawning and Attaching Lights

Click **Add light** on the authoring toolbar to spawn:

- **Sphere**, **Spot**, **Rect**, **Disk**, **Cylinder**, **Distant**, or **Dome** lights.

To attach a light to a captured object (for example, a streetlamp or wall sconce so every instance of that lamp in the game inherits your light):

1. Select the light.
2. Click **Pick parent in viewport** in the **PROPERTIES** panel and click the target captured mesh in the 3D viewport.
3. Click **Detach** at any time to return the light to world space.

Tip: With a directional or shaped light selected, press **`Shift+T`** over the viewport to aim it directly at the surface under your cursor.

## Light Properties

- **Color / Radiance / Exposure (stops):** Set physical emission color and intensity.
- **Use color temperature / Temperature (K):** Drive light color from Kelvin temperature (for example, `2700 K` warm tungsten, `6500 K` daylight).
- **Shape & Cone:** Radius, dimensions, cone angle (degrees), and cone softness.

## Lights in Fog and Haze (`inputs:volumetric_radiance_scale`)

Every light except Dome lights exposes two volumetric controls in the **Light** section:

- **Show in fog and haze:** Uncheck to exclude a light from fog and haze while still lighting surfaces normally. Re-checking restores your previous strength (or `1.0` after reopening the project).
- **Fog and haze strength:** Scales how strongly the light contributes to volumetric fog and haze (`1.0` is normal, range `0` to `65504`).

Both controls write a single USD attribute, `inputs:volumetric_radiance_scale` (`float`), written only when changed from default. It works on both newly added lights and captured lights overridden by your mod.

<details markdown="1">
<summary>Technical details: runtime support for volumetric_radiance_scale and gobos</summary>

- **Volumetric fog/haze:** Supported by stock RTX Remix (since its 03/2025 update) and Remix Plus on Sphere, Rect, Disk, Cylinder, and Distant lights (not Dome lights). Remix Plus's NUMOS sky haze uses it on all of those except Distant lights (since NUMOS has its own sun). The viewport sends it to both runtimes; OpenRemix applies it in the viewport, though it does not yet read it from packaged mods.
- **Light gobos (Remix Plus):** Sphere lights expose all 24 `inputs:shaping:gobo:*` attributes from Remix Plus's `LightGobos.md` specification (the first attribute applies the light's shaping without narrowing it). Gobos work in game; they are not yet previewed in the viewport because `remixapi_LightInfoGoboEXT` (API 1.8) expects a texture hash.

</details>
