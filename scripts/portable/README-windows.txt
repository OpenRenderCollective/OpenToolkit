OpenToolkit - portable Windows x86_64 build

Extract the whole archive to a writable folder, then run OpenToolkit.cmd.
A GPU and driver with Vulkan ray tracing are required. Nothing else needs installing.

Both renderers are included; choose one beside Render:
  OpenRemix    runtime\openremix
  Remix Plus   runtime\remix-plus (compiles its shaders on the first run)
build-info.json records their exact versions. These are the editor's preview
runtimes: they do not replace the runtime installed in your game.

Settings are kept in data\. The runtimes write caches and logs in app\.
Set OPENREMIX_RUNTIME_PATH or REMIX_RUNTIME_PATH to use another runtime, and
REMIX_STUDIO_SETTINGS_DIR to keep settings elsewhere.

Open a project directly:  OpenToolkit.cmd --project=C:\path\to\project.usda
Startup check:            OpenToolkit.cmd --headless --quit-after 3

Third-party terms are in licenses\ and in each runtime's folder. This software
contains source code provided by NVIDIA Corporation.
