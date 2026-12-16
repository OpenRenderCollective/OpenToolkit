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

- **Non-destructive symlink:** OpenToolkit creates a symlink inside `rtx-remix/mods/` pointing to your project. Existing mod folders are never overwritten.
- **Automatic hot reload:** Edits, Undo, and Redo trigger Remix's mod hot-reload automatically (updates may take a moment depending on scene size).
- **Save still controls disk persistence:** Hot reload previews your live edits in game while **Save** still controls what is permanently saved to your project files.
- **Enable in game:** If the linked mod is new, enable it once in the game's Remix menu (`Alt+X`).
- **Safe Unlink:** Unlinking removes only the shortcut/symlink inside `rtx-remix/mods/`; your project files are never deleted.
