# Asset Library and Ingestion

The **ASSET LIBRARY** at the bottom of the workspace manages all models, materials, and textures ingested into your project.

![Asset Library with ingested material and mesh thumbnails and inspector preview](../assets/screenshots/asset-browser-ingestion.png)

## Supported File Formats

- **3D Models:** `.usd`, `.usda`, `.usdc`, `.gltf`, `.glb`, `.fbx`, `.obj`
  - Model import automatically preserves second UV channels into `primvars:st1` (`texCoord2f[]`) on the USD mesh through save and packaging.
- **Textures & Images:** `.png`, `.jpg`, `.jpeg`, `.tga`, `.exr`, `.hdr`, `.dds`

## Ingesting Assets

You can bring assets into your project in two ways:

1. **Drag and drop:** Drag one or more model or image files from your file manager directly into the OpenToolkit window.
2. **Ingest asset button:** Click **Ingest asset** on the authoring toolbar and select files from the picker. Use **Cancel import** to stop a queued batch.

Ingestion runs asynchronously in the background via OpenUSD (`native/ingestion.cpp`), writes project-local USD assets under your project's `assets/` folder, and automatically renders preview thumbnails for each card.

## Organizing and Finding Assets

- **Folders (left pane):** Click **New folder** or **Remove folder** to organize assets into subfolders, and use the breadcrumbs bar to navigate.
- **Search & Filter:** Type in **Search all assets...** to filter by name, or switch the dropdown on the right between **All**, **Meshes**, and **Materials**.
- **Retry preview / Refresh / Show in file manager:** Re-render thumbnails, rescan the asset directory, or open the folder on disk.

## Applying Assets to the Scene

Select an asset card in the Asset Library to inspect its large preview thumbnail, project path, and source file in the **PROPERTIES** panel. Then use the toolbar buttons (or double-click the card):

- **Add mesh** *(or double-click a mesh card)*: Adds the mesh to the scene under `StudioAssets`.
- **Replace mesh:** Replaces the currently selected captured mesh with the chosen Asset Library mesh. Captured meshes can be reverted back to the original capture geometry at any time from the inspector.
- **Replace material** *(or double-click a material card)*: Replaces the material on the currently selected mesh or material prim.
