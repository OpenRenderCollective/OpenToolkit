# Game Link (Hot Reload)

**Game Link** connects your OpenToolkit project directly to a game's `rtx-remix/mods` directory so edits, Undo, and Redo hot-reload live inside the running game.

![Link project to game dialog showing game folder picker, mod folder name, and hot reload behavior](../assets/screenshots/game-link.png)

## How to Link a Project

1. Open or create a project in OpenToolkit.
2. Click **Link to game...** on the left side of the authoring toolbar.
3. Click **Browse...** next to **Game folder (or rtx-remix/mods)** and select either your game's root folder or its `rtx-remix/mods` folder.
4. Confirm or customize the **Mod folder name** (defaults to your project name).
5. Click **Link to game**.

## How Live Updates Work

- **Live mod folder:** OpenToolkit exports your current edits to a folder next to your project file (`<project>.usda.studio-live`) and creates a symlink to it inside `rtx-remix/mods/`. An existing mod folder with the same name is never overwritten; pick another name instead.
- **Automatic hot reload:** Edits, Undo, and Redo re-export that folder and trigger Remix's mod hot reload (updates may take a moment depending on scene size). **Sync now** re-exports it by hand.
- **Save still controls your project files:** The game shows your unsaved edits; **Save** is what writes them to your project.
- **Load order:** If another mod in the folder already replaces the same assets, OpenToolkit may give the link a name that sorts ahead of it (starting with `000_` or `!`) so your edits win. The dialog tells you when it renames the link and lists any existing mods whose attachments it kept. Refresh the game's mod list or restart the game once after that.
- **Enable in game:** If the linked mod is new, enable it once in the game's Remix menu (`Alt+X`).
- **Safe Unlink:** Unlinking removes only the symlink inside `rtx-remix/mods/`; your project files are never deleted.

!!! note "Windows: symlink permission"
    Creating the symlink needs Windows **Developer Mode** turned on (Settings → System → For developers), or running OpenToolkit with permission to create symbolic links. Without it, linking fails with "Could not create the game symlink".
