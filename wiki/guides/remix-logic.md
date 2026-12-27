# Remix Logic Editor

The **Logic** tab beside the **Viewport** tab lets you visually create, wire, and validate RTX Remix Logic graphs (OmniGraph prims under mesh replacements, light replacements, or `/RootNode/logic`).

![Remix Logic tab showing connected Camera, Mesh Proximity, and Rtx Option Layer Action nodes with live validation panel](../assets/screenshots/logic-editor.png)

## Creating and Editing Graphs

1. Switch to the **Logic** tab in the center panel.
2. Pick an existing graph from the dropdown, or select a captured mesh or light and click **New graph**.
3. **Add nodes:** Click **Add node**, right-click the canvas, or drag a wire out into empty space to open the searchable component palette. Dropping a wire onto a chosen component automatically connects the matching port.
4. **Edit inputs inline:** Any input port without an incoming wire can be edited directly on the node. For prim target inputs, click **Use selection** to fill in the prim currently selected in the Scene tree.
5. **Organize with frames:** Select nodes, enter a label in **frame text**, and click **Frame** to group them.
6. **Standard shortcuts:** Copy, paste, duplicate, delete, undo, and redo all share the project's main undo stack. Moving or duplicating an asset automatically repoints its graphs' wires.

## Component Catalogue and Autocomplete

OpenToolkit ships with the complete Remix Plus Logic catalogue (`app/logic/catalogue`, checked against Remix Plus `dev` `1ee4a2c`):

- **80 `.ogn` components** (including Remix Plus's `Rtx Option Write` and `Game Value` components).
- **The runtime's 1,785 options and its game value keys:** In an `Rtx Option` component, option names autocomplete from options matching that port's type (option writes omit read-only options the runtime refuses). In a `Game Value` component, keys autocomplete from the runtime's known game values.

## Live Validation Panel

The diagnostic list beneath the graph canvas continuously validates your graph against the runtime's parser rules and flags anything the runtime would reject or ignore:

- Missing component types, cycles/loops, dangling wires, type mismatches, and invalid enum values.
- Prim targets pointing outside the graph's replacement scope or to nonexistent prims.
- Invalid `Rtx Option Write` targets (wrong type, start-up only, `rtx.graph.*`, user settings, costly or unknown option names) and unknown `Game Value` keys.
- Reminders when `rtx.graph.enableOptionWrites` (for option writes) or `rtx.graph.enableGlobalGraphs` (for `/RootNode/logic` global graphs) must be enabled in your project's `rtx.conf`.

Click any error in the validation list to jump straight to the offending node.

<details markdown="1">
<summary>Technical details: Logic document ops and custom catalogues</summary>

- All Logic edits go through native USD document ops (`logic_list`, `logic_describe`, `logic_validate`, `logic_create`, `logic_delete`, `logic_add_node`, `logic_remove_nodes`, `logic_set_value`, `logic_connect`, `logic_disconnect`, `logic_move`, `logic_frame`, `logic_copy`, `logic_paste`, `logic_duplicate`) that emit `scene_update: "logic"`, so logic edits never trigger unnecessary viewport redraws.
- They serialize the exact USD format RTX Remix Toolkit produces and refuse invalid edits (type mismatches, loops, booleans serialized as token text).
- You can load an alternate `.ogn` folder or a runtime's `remix-logic-catalogue.json` via `logic_catalogue {path}`.

</details>
