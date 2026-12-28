# Install and Build

OpenToolkit runs on both **Windows** and **Linux**. Until prebuilt release archives are published on GitHub Releases, you build and launch it with one Python script: `scripts/bootstrap.py`.

## First launch: the Welcome screen

When OpenToolkit starts, it opens the Welcome screen where you can reopen a recent project, open an existing `.usda` workfile, or start a new project from a Remix capture.

![OpenToolkit welcome screen](../assets/screenshots/welcome-screen.png)

## Requirements

- An x86_64 PC running Windows or Linux, with a GPU and driver that support Vulkan.
- Python 3 (with `venv`) and Git.
- A C++ compiler: Clang on Linux; on Windows, `clang-cl` from a Visual Studio developer prompt.
- `bootstrap.py` installs CMake, Ninja, SCons, and Meson into `.work/` itself.
- For the Remix Plus viewport on Linux: Wine with a working Vulkan driver, and an xwin Windows SDK (see below).

## Quick build (OpenRemix viewport)

Clone the repository:

```sh
git clone https://github.com/OpenRenderCollective/OpenToolkit.git
cd OpenToolkit
```

Then build and launch (same steps on Windows and Linux):

```sh
python scripts/bootstrap.py deps
python scripts/bootstrap.py godot
python scripts/bootstrap.py editor
python scripts/bootstrap.py openremix
python scripts/bootstrap.py run
```

On Linux, you can also run `python scripts/bootstrap.py remix` to build the stock RTX Remix runtime (with OpenToolkit's viewport patch) for the **Remix** renderer. Running `python scripts/bootstrap.py` with no arguments runs every build step and the test suite (Linux only, since the stock RTX Remix step is Linux-only).

Each step is cached inside `.work/` and `build/`, so after a code update you usually only need:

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

<details markdown="1">
<summary>Technical details: dependencies, portable packaging, and CMake build</summary>

- `bootstrap.py deps` fetches and builds OpenUSD and the C++ dependencies pinned in `dependencies.lock.json`.
- `bootstrap.py godot` builds the custom Godot 4 editor with the external Vulkan frame patch (`patches/godot-external-frame.patch`).
- `bootstrap.py editor` compiles the native GDExtension (`app/bin/libremix_editor.so` on Linux or `.dll` on Windows) and the native renderer worker.
- `bootstrap.py openremix` builds the OpenRemix runtime used by the OpenRemix viewport.
- `bootstrap.py portable` assembles a portable package: an archive on Linux (without the Windows Remix Plus worker), or a folder on Windows with prebuilt OpenRemix and Remix Plus runtimes. See [Portable packaging](../developers/building.md#portable-packaging).
- For manual CMake/clang-cl flags and developer builds, see [Building from source](../developers/building.md).

</details>
