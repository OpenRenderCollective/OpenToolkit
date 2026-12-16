# Workspace Tour

OpenToolkit's interface is organized into six resizable panels around the central 3D viewport and Logic graph canvas. (The title bar currently still reads **REMIX STUDIO**, the editor's working name.)

![OpenToolkit workspace overview with all panels](../assets/screenshots/workspace-overview.png)

## Top Header and Authoring Toolbar

- **Header bar (top):** Shows the active project filename (with a `•` dot when there are unsaved changes) and quick buttons for **Recent projects**, **New from capture**, **Open**, **Save**, and **Package mod**.
- **Authoring toolbar (second row):**
  - **Link to game...**: Connect the project directly to a running game's `rtx-remix/mods` folder for live hot-reload. See [Game Link](../guides/game-link.md).
  - **Undo / Redo**: Full transaction history shared across scene edits, transforms, materials, lights, layers, and Remix Logic graphs.
  - **Ingest asset / Cancel import**: Import models and textures into the Asset Library (or drag and drop files directly onto the window).
  - **Add mesh / Replace mesh / Replace material**: Apply the selected Asset Library item to the scene or current selection.
  - **Add light**: Menu to spawn Sphere, Spot, Rect, Disk, Cylinder, Distant, or Dome lights.
  - **Duplicate / Delete**: Duplicate or remove the currently selected scene prim.

## Left Column: Captures, Scene, and Layers

Drag the horizontal divider bars between these three panes to resize them:

1. **CAPTURE:** Lists every `.usda` capture in your capture folder. Click a capture to load or switch to it; click **Capture folder...** to point at a game's `rtx-remix/captures` directory.
2. **SCENE:** Hierarchical USD prim tree (`RootNode`, `Looks`, `meshes`, `instances`, `StudioAssets`). Click any mesh, material, or light to inspect and edit it.
3. **LAYERS:** Displays `mod.usda` and any sublayers it composes. Click a layer to make it the active authoring target; use **New**, **Add...**, and **Remove** to manage sublayers.

## Center Area: Viewport and Logic Tabs

- **Viewport tab:** Houses the 3D Layout view and live path-traced preview (`Remix` or `OpenRemix`), camera controls (`Game camera`, `Drone`/`Orbit`, `Frame all`, `Frame selection`), transform tools (`Move`, `Rotate`, `Snap`), and **Render settings**.
- **Logic tab:** Switches the center canvas to the visual [Remix Logic Editor](../guides/remix-logic.md) for OmniGraph editing and validation.

## Right Column: Properties Inspector

Context-sensitive inspector that adapts to whatever you select:

- **Mesh selected:** Transform, bound material, surface model, object flags, and all 25 Remix Categories.
- **Material selected:** Full AperturePBR + Remix Plus material parameters (base PBR, iridescence, subsurface, animation, texture transform, clear coat, OpenPBR, detail layers, Remix Flags).
- **Light selected:** Parent attachment, light type, radiance/exposure/temperature, fog & haze visibility, shape, cone, and gobo attributes.
- **Asset Library item selected:** Large preview thumbnail, asset path, and source file location.

## Bottom Panels: Asset Library and Output Log

- **ASSET LIBRARY:** Folder tree, search bar, type filter (`All`, `Meshes`, `Materials`), and thumbnail grid for ingested assets. Double-clicking a material replaces the selected material; double-clicking a mesh adds it to the scene.
- **Show output / Hide output (bottom-left toggle):** Expands the diagnostic log showing status messages, ingestion results, renderer logs, and warnings.
