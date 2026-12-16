# Viewport and Transforms

The central **Viewport** tab lets you inspect your capture in a fast 3D Layout view or switch on live path-traced rendering, while moving, rotating, and scaling meshes and lights with interactive gizmos or keyboard shortcuts.

![3D Viewport showing selected mesh with Move gizmo and toolbar](../assets/screenshots/mesh-and-categories.png)

## Camera Navigation

Choose between two camera modes in the viewport toolbar:

- **Drone (default):** Free-fly camera. Press **`Z`** over the viewport to capture the mouse for `WASD` flying and mouse look; press **`Z`** or **`Esc`** to release. You can also right-drag or middle-drag to look and scroll the mouse wheel to zoom.
- **Orbit:** Orbits around the current pivot/selection.
- **Game camera:** Snaps the viewport directly to the exact camera pose the game had when the capture was taken.
- **Frame all** / **Frame selection (`F`):** Centers the camera on the entire scene or the currently selected object.

## 3D Gizmos and Snapping

Select any mesh, instance, or light in the viewport or Scene tree to display its 3D transform gizmo:

- **Move / Rotate selector:** Switches between the colored X/Y/Z translation arrows and rotation rings.
- **Snap toggle:** Snaps translations to **1 unit** increments, rotations to **15 degree** steps, and scaling to steps of **0.1**.
- Dragging a gizmo streams live transform previews to the path-traced renderer when enabled, and commits a single undoable transaction on release. Press **`Esc`** during a drag to cancel.

## Keyboard Shortcuts

All viewport transform shortcuts follow Blender conventions and are summarized right beneath the viewport:

| Shortcut | Action |
| --- | --- |
| `G` | Move (grab) selection |
| `R` | Rotate selection |
| `S` | Scale selection |
| `Shift+D` | Duplicate selected object and immediately move the copy (Blender behavior) |
| `Alt+drag` (gizmo) | Duplicate selected object and drag the copy along the clicked gizmo handle |
| `X` / `Y` / `Z` (during transform) | Lock transform to the X, Y, or Z axis |
| `Shift+T` | Aim the selected light toward the point under the cursor |
| `Ctrl+T` | Place the selected object directly onto the surface under the cursor |
| `Left click` | Confirm active transform |
| `Esc` | Cancel active transform (or exit Drone mouse-capture mode) |
| `Z` (over viewport) | Toggle Drone fly mode (`WASD` + mouse look) |
| `F` | Frame selection |

## Numeric Transform Fields

For exact coordinates, expand the **Transform** section at the top of the **PROPERTIES** inspector to type Translation, Rotation (degrees), and Scale values directly. Each field has a reset button on the right to revert to the captured value.
