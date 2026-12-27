# Meshes and Remix Categories

Selecting a captured mesh or instance in the viewport or **SCENE** tree lets you transform it, replace or revert its geometry, inspect its bound material, and tag it with any of the 25 RTX Remix categories.

![Mesh inspector scrolled to show all Remix Categories toggles](../assets/screenshots/mesh-and-categories.png)

## Mesh Properties

- **Transform:** Translation, Rotation (degrees), and Scale. Edits to a captured mesh apply to its instances across the scene.
- **Bound material:** Shows the material assigned to this mesh and exposes its full material controls directly below the mesh section, so you can tweak a mesh's material without switching selection.
- **Object section:** Includes **Double-sided** (`doubleSided`) and mesh replacement/revert actions.

## All 25 Remix Categories

The **Remix Categories** section exposes every category supported by stock RTX Remix and Remix Plus, including:

- World UI, World matte, Sky
- Ignore, Ignore lights, Ignore anti-culling, Ignore motion blur, Ignore opacity micromap, Ignore alpha channel, Hidden
- Particle, Beam, Decal, Dynamic decal, Single offset decal, No offset decal
- Force cutout, Terrain, Animated water
- Third-person player model, Third-person player body
- Ignore baked lighting, Particle emitter, Smooth normals, Hair cards

Hover any category to see a tooltip explaining what it does in RTX Remix / Remix Plus and whether OpenRemix acts on it in the preview viewport.

## Second Texture Coordinate Set (`primvars:st1`)

When you import a model (`.fbx`, `.gltf`, `.glb`, `.obj`) that contains a second UV channel, OpenToolkit writes it to `primvars:st1` (`texCoord2f[]`) on the USD mesh and preserves it through save and mod packaging. Captured and ingested USD meshes keep their existing `primvars:st1` as well.

<details markdown="1">
<summary>Technical details: viewport vs in-game second UV set</summary>

- In the Remix Plus viewport worker, `primvars:st1` is sent via `remixapi_MeshInfoSecondaryTexcoordEXT` whenever `remixapi_GetSecondaryTexcoordVersion` is `1` or higher.
- The viewport picks a mesh's primary UV set using the same priority order as the game (`primvars:st`, `uv`, `st0`, `st1`, `st2`, `UVMap`). A mesh whose primary set is already `st1` has no separate second set.
- Note: in game, Remix Plus's USD mesh importer currently reads only the primary UV set per mesh (`st1` alongside `st` is ignored in game until USD multi-UV support is enabled in the runtime).

</details>
