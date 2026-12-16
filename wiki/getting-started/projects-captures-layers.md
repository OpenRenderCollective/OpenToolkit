# Projects, Captures, and Layers

OpenToolkit authors standard OpenUSD mod layers compatible with RTX Remix, Remix Plus, and OpenRemix.

## Creating and Opening Projects

From the Welcome screen (or the top header bar):

- **New from capture:** Pick a `.usda` capture file (typically inside `<game>/rtx-remix/captures/`) and choose where to save your project workfile. OpenToolkit creates a project linking that capture and an empty `mod.usda` layer.
- **Open:** Open an existing OpenToolkit or RTX Remix Toolkit `.usda` workfile.
- **Recent projects:** Reopen previous projects from the Welcome screen.

![Welcome screen with project creation and recent projects](../assets/screenshots/welcome-screen.png)

## Working with Multiple Captures

A single mod often spans multiple areas or lighting conditions captured from the game.

1. Click **Capture folder...** in the **CAPTURE** panel and select your game's `rtx-remix/captures` folder.
2. Every capture in that folder appears in the list.
3. Click any capture to switch the loaded scene context while keeping your mod layers intact.

## Organizing Edits with USD Layers

The **LAYERS** panel shows `mod.usda` at the root and every sublayer composed under it:

![Workspace showing multiple captures and nested mod sublayers](../assets/screenshots/materials-inspector.png)

- **Active authoring layer:** The highlighted layer receives all new edits (transforms, material overrides, spawned lights, replacements, and logic graphs). Click any layer to switch the authoring target.
- **New:** Create a new `.usda` sublayer nested under the currently selected layer (for example, `lighting_and_materials.usda`).
- **Add...:** Attach an existing `.usda` file as a sublayer.
- **Remove:** Detach the selected sublayer from the project (the `.usda` file on disk is kept).

## Saving and Packaging a Mod

- **Save:** Writes all dirty layers to disk. An unsaved project displays a `•` dot beside the project name in the header.
- **Package mod:** Exports a self-contained mod folder (`mod.usda`, composed sublayers, and referenced assets) ready to drop into a game's `rtx-remix/mods/` directory or upload to Nexus / ModDB.

<details markdown="1">
<summary>Technical details: CRLF line-ending preservation</summary>

USD writes `.usda` text with LF line endings by default. When OpenToolkit opens a layer whose file on disk uses Windows CRLF line endings (such as layers written by NVIDIA's RTX Remix Toolkit on Windows), it saves that layer and its packaged copy back with CRLF so version-control diffs contain only your actual edits. New layers are written with LF.

</details>
