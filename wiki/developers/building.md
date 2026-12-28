# Building from Source

## Standard Bootstrap Build

`scripts/bootstrap.py` builds the dependencies, the patched Godot 4 editor, the native C++ extension, and the OpenRemix runtime. On Linux, `bootstrap.py remix` also builds the stock RTX Remix runtime with OpenToolkit's viewport patch (Windows uses the upstream build instead). The usual order:

```sh
python scripts/bootstrap.py deps
python scripts/bootstrap.py godot
python scripts/bootstrap.py editor
python scripts/bootstrap.py openremix
python scripts/bootstrap.py test
python scripts/bootstrap.py run
```

Running `python scripts/bootstrap.py` with no arguments runs every build step and the test suite (Linux only, since the stock RTX Remix step is Linux-only).

## Cross-Building the Remix Plus Worker on Linux

Because Remix Plus's API headers include `windows.h`, `remix-renderer-plus` and `remix_plus_submission_tests` are Windows executables. On Linux, CMake skips them automatically unless cross-compiled with `clang-cl` and an [xwin](https://github.com/Jake-Shadle/xwin) Windows SDK (the same toolchain used to build `dxvk-remix` on Linux).

### Recommended (automated)

```sh
export DXVK_XWIN_ROOT=/path/to/xwin-sdk
python scripts/bootstrap.py remix-plus --remix-plus-source /path/to/built/dxvk-remix
```

### Manual `clang-cl` build

<details markdown="1">
<summary>Manual cross-compile commands for remix-renderer-plus.exe and submission tests</summary>

```sh
CL=<dxvk-remix>/scripts-common/xwin/clang-cl
$CL /std:c++17 /EHsc /O2 /MD /clang:-fuse-ld=lld /DREMIX_PLUS_API=1 /DNOMINMAX \
  /Inative /Ibuild/generated /Ibuild/_deps/json-src/single_include /I<dxvk-remix>/public/include \
  native/renderer_main.cpp native/channel.cpp /Feremix-renderer-plus.exe user32.lib

$CL /std:c++17 /EHsc /O2 /MD /clang:-fuse-ld=lld /DREMIX_PLUS_API=1 /DNOMINMAX \
  /Inative /Ibuild/_deps/json-src/single_include /I<dxvk-remix>/public/include \
  tests/remix_plus_submission_tests.cpp /Feremix_plus_submission_tests.exe

wine remix_plus_submission_tests.exe
```

When compiling against headers that declare the newer Remix Plus structs (such as current Remix Plus `dev`), add:
`/DREMIX_PLUS_HEADER_MATERIAL_EXTS=1 /DREMIX_PLUS_HEADER_SKY_LIT_PARTICLE=1 /DREMIX_PLUS_HEADER_OPEN_PBR=1`.
CMake and `scripts/bootstrap.py` detect these automatically.

</details>

## Portable Packaging

### Windows

From a Visual Studio x64 developer prompt, with the dependencies and Godot built:

```sh
python scripts/bootstrap.py editor --remix-plus-source <dxvk-remix checkout>
python scripts/bootstrap.py portable
python scripts/test_portable_windows.py --gpu
```

This writes `dist/OpenToolkit-windows-x86_64`, started with `OpenToolkit.cmd`. The checkout only supplies Remix Plus's API headers for the worker. The OpenRemix and Remix Plus runtimes are downloaded from the releases named in `runtimes.lock.json` and checked against their SHA-256: Remix Plus is pinned to a version, while OpenRemix publishes only a rolling nightly. `build-info.json` in the package records the exact versions. Without `--gpu`, the test needs no graphics card.

The **Build** workflow (`.github/workflows/build.yml`) does the same on every push to `master` and every pull request, and uploads the package as an artifact.

### Windows, from Linux

`scripts/cross_windows.py` compiles this checkout's extension, workers and (with `--test`) native tests for Windows on
Linux, and puts them, with `app/`, into an unpacked Windows package. The package (CI's `OpenToolkit-windows-x86_64`)
brings the Godot editor, the C++ runtime and both preview runtimes. It needs OpenRemix cross-built for Windows once: its
`_work/deps/xwin` holds the Windows SDK, OpenUSD and oneTBB.

```sh
python scripts/cross_windows.py --test    # ../OpenRemix, ../dxvk-remix and ../OpenToolkit-windows by default
scripts/run_windows.sh --project=/path/to/project.usda
```

`run_windows.sh` starts the editor under Steam's Proton 11.0, with DLSS. `REMIX_PLUS=<dxvk-remix>/_output/d3d9.dll` runs
your own Remix Plus build in the viewport, and `OPENREMIX=<folder>/remix.dll` your own OpenRemix. `cross_windows.py
--openremix-runtime <folder>` and `--remix-plus-runtime <folder>` put such a build into the package for good. Settings and the Proton
prefix stay in the package's `data/`. Delete `build-windows/` to start over.

### Linux

To assemble a portable archive (x86_64):

```sh
python scripts/bootstrap.py portable
```

This runs `scripts/package_portable.py` with the OpenRemix paths filled in. The portable package does not include the Windows Remix Plus worker.
