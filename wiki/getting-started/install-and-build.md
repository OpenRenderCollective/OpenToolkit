# Install and Build

OpenToolkit runs on both **Windows** and **Linux**. Until prebuilt release archives are published on GitHub Releases, you build and launch it with a single Python script: `scripts/bootstrap.py`.

## First launch: the Welcome screen

When OpenToolkit starts, it opens the Welcome screen where you can reopen a recent project, open an existing `.usda` workfile, or start a new project from a Remix capture.

![OpenToolkit welcome screen](../assets/screenshots/welcome-screen.png)

## Quick build (OpenRemix / native)

Clone the repository and run the bootstrap steps:

```sh
git clone https://github.com/OpenRenderCollective/OpenToolkit.git
cd OpenToolkit
python scripts/bootstrap.py deps
python scripts/bootstrap.py godot
python scripts/bootstrap.py editor
python scripts/bootstrap.py run
```

Each step is cached inside `.work/` and `build/`, so subsequent rebuilds after code updates only need:

```sh
python scripts/bootstrap.py editor
python scripts/bootstrap.py run
```

## Quick build with Remix Plus viewport on Linux

To preview scenes with the **Remix Plus** path tracer on Linux (via Wine + the built-in Vulkan frame-relay layer), point `bootstrap.py` at a built [Remix Plus](https://github.com/RemixProjGroup/dxvk-remix) checkout and your `xwin` Windows SDK:

```sh
export DXVK_XWIN_ROOT=/path/to/xwin-sdk
python scripts/bootstrap.py remix-plus --remix-plus-source /path/to/built/dxvk-remix
python scripts/bootstrap.py run
```

See [Remix Plus on Linux](../guides/remix-plus-linux.md) for Wine prefix behavior, first-run shader compilation, and known limits.

## Opening a project from the command line

You can skip the Welcome screen and open a project directly:

```sh
python scripts/bootstrap.py run -- --project=/path/to/mod_project.usda
```

<details>
<summary>Technical details: dependencies, portable packaging, and CMake build</summary>

- `bootstrap.py deps` fetches and builds OpenUSD and the C++ dependencies pinned in `dependencies.lock.json`.
- `bootstrap.py godot` builds the custom Godot 4 editor with the external Vulkan frame patch (`patches/godot-external-frame.patch`).
- `bootstrap.py editor` compiles the native GDExtension (`app/bin/libremix_editor.so` on Linux or `.dll` on Windows) and the native renderer worker.
- Portable archives can be assembled with `scripts/package_portable.py` (note: the portable package does not include the Windows Remix Plus worker on Linux).
- For manual CMake/clang-cl flags and developer builds, see [Building from source](../developers/building.md).

</details>
