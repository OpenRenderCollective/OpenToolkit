# Remix Plus on Linux

Remix Plus's runtime is a Windows `d3d9.dll`. On Linux, OpenToolkit runs the Windows `remix-renderer-plus.exe` worker under Wine and embeds its path-traced frames directly inside the Linux viewport with minimal overhead.

## Setup and Launch

You need a working Vulkan driver under Wine and an [xwin](https://github.com/Jake-Shadle/xwin) Windows SDK (the same SDK used to cross-build Remix Plus on Linux):

```sh
export DXVK_XWIN_ROOT=/path/to/xwin-sdk
python scripts/bootstrap.py remix-plus --remix-plus-source /path/to/built/dxvk-remix
python scripts/bootstrap.py run
```

What `bootstrap.py remix-plus` does:

1. Builds the Linux OpenToolkit editor.
2. Cross-builds `build/remix-renderer-plus.exe` with `clang-cl`.
3. Registers the Remix Plus checkout's `_output/d3d9.dll` as the Remix renderer's runtime.

## Wine Prefix and First-Run Shader Compile

- **Automatic Wine prefix:** When the configured Remix runtime is a `.dll`, the Linux editor launches the worker with `wine` on `PATH` (or `REMIX_WINE`). If `WINEPREFIX` is unset, OpenToolkit creates a dedicated prefix in the editor's data folder on first use (takes ~1 minute; nothing extra needs to be installed in it). If `WINEPREFIX` is set, that prefix is used.
- **First-run shader compilation:** On the very first run, Remix Plus compiles its Vulkan shader pipelines and shows its progress screen in the viewport. This can take **10 minutes or more** (most of it in `composite_sky_provider`). Subsequent runs load from the pipeline cache in under a second.

## Known Limits

- **DLSS under plain Wine:** DLSS requires NVIDIA's NGX libraries in the Wine prefix (Proton ships them; plain Wine does not). Without NGX, Remix Plus automatically falls back to its other upscalers (such as TAAU).
- **Swapchain format:** Runtimes presenting in an sRGB swapchain format other than `R8G8B8A8_SRGB` will appear darker than expected (logged by the frame-relay layer). Remix Plus presents in `R8G8B8A8_UNORM`, which copies accurately as-is.
- **Portable package:** The Linux portable archive (`scripts/package_portable.py`) does not bundle the Windows Remix Plus worker.

<details markdown="1">
<summary>Technical details: Vulkan frame-relay layer (VK_LAYER_OPENTOOLKIT_frame_relay) and performance</summary>

A native Linux worker hands Godot a Vulkan image and two semaphores as file descriptors over a Unix socket (`native/shared_frame.h`). A Windows process under Wine cannot export Linux file descriptors directly because Wine exposes Windows handles.

To bridge this cleanly, OpenToolkit loads a small Vulkan layer (`VK_LAYER_OPENTOOLKIT_frame_relay`, built from `native/frame_relay_layer.cpp` into `build/frame_relay/`) into the Wine worker process via `VK_INSTANCE_LAYERS` and `VK_ADD_LAYER_PATH`:

1. The Vulkan loader places the layer below Wine's Vulkan translation layer, where it sees the real Linux Vulkan device.
2. When Remix Plus creates its device, the layer allocates the shared Vulkan image and semaphores and sends their file descriptors over the editor's Unix socket.
3. Because Remix Plus presents asynchronously on its own thread, the worker and layer coordinate frame counts via a small `<socket>.frames` file beside the socket so the editor only waits on a shared frame when a GPU copy was actually submitted (`shared_frame` in the worker response).
4. The layer is inactive unless `OPENTOOLKIT_FRAME_CHANNEL` is set. If sharing fails or the layer is missing, the worker falls back to showing its preview in its own window and reports the reason on the status line.

**Measured overhead** (960x540, RTX 5080, via `OPENTOOLKIT_FRAME_RELAY_LOG=1`):

- Record & submit copy: `0.02` to `0.06 ms` per frame.
- GPU wait: `0.04` to `0.1 ms` on cheap frames (progress screen), `1` to `4 ms` behind a full path-traced frame.

</details>
