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

To assemble a portable archive (Linux x86_64 only):

```sh
python scripts/bootstrap.py portable
```

This runs `scripts/package_portable.py` with the OpenRemix paths filled in. The portable package does not include the Windows Remix Plus worker.
