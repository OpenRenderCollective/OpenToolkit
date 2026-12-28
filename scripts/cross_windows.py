#!/usr/bin/env python3
"""Cross-build the Windows editor on Linux, into a copy of the Windows package.

CI's OpenToolkit-windows-x86_64 package holds the rest: the Godot editor, the C++
runtime and both preview runtimes. This compiles the extension, the workers and
their tests with clang-cl against the Windows SDK, OpenUSD and oneTBB that
OpenRemix's own cross-build keeps (scripts/linux/build-windows-remix.py there), and
puts them, their DLLs and this checkout's app/ into the package. The editor then
runs under Proton: scripts/run_windows.sh."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys

import bootstrap

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build-windows"


def run(*args, **options):
    print("+", *args, flush=True)
    subprocess.run([str(arg) for arg in args], check=True, **options)


def newer_copy(source, target):
    if not target.exists() or source.stat().st_mtime_ns != target.stat().st_mtime_ns or source.stat().st_size != target.stat().st_size:
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--openremix-deps", type=Path, default=Path(os.environ.get("OPENREMIX_XWIN", ROOT.parent / "OpenRemix/_work/deps/xwin")),
                        help="OpenRemix's _work/deps/xwin")
    parser.add_argument("--remix-plus-source", type=Path, default=ROOT.parent / "dxvk-remix", help="Remix Plus checkout, for its API headers")
    parser.add_argument("--package", type=Path, default=ROOT.parent / "OpenToolkit-windows", help="The unpacked Windows package to update")
    parser.add_argument("--openremix-runtime", type=Path, help="A Windows OpenRemix build (its _work/dist/windows/openremix) to put into the package")
    parser.add_argument("--remix-plus-runtime", type=Path, help="A Remix Plus build (its _output) to put into the package")
    parser.add_argument("--jobs", type=int, default=min(os.cpu_count() or 4, 12))
    parser.add_argument("--test", action="store_true", help="Also build the native tests and run them under Wine")
    args = parser.parse_args()
    deps, plus, package = args.openremix_deps.resolve(), args.remix_plus_source.resolve(), args.package.resolve()
    toolchain = deps / "clang-cl-xwin.cmake"
    for path, what in [(toolchain, "build OpenRemix for Windows once"), (deps / "usd/pxrConfig.cmake", "build OpenRemix for Windows with USD once"),
                       (plus / "public/include/remix/remix_c.h", "--remix-plus-source"), (package / "bin/OpenToolkit.exe", "--package: unpack CI's Windows package")]:
        if not path.exists():
            parser.error(f"Missing {path} ({what})")
    common = ["-G", "Ninja", "-DCMAKE_BUILD_TYPE=Release", f"-DCMAKE_TOOLCHAIN_FILE={toolchain}", "-DCMAKE_POLICY_DEFAULT_CMP0091=NEW"]

    assimp = BUILD / "assimp"
    if not (assimp / "lib").exists():
        # (Its version resource has a copyright sign in Windows's own code page.)
        run("cmake", "-S", bootstrap.archive("assimp"), "-B", BUILD / "assimp-build", *common, f"-DCMAKE_INSTALL_PREFIX={assimp}",
            "-DASSIMP_BUILD_TESTS=OFF", "-DASSIMP_BUILD_ASSIMP_TOOLS=OFF", "-DASSIMP_WARNINGS_AS_ERRORS=OFF", "-DASSIMP_INSTALL_PDB=OFF", "-DCMAKE_RC_FLAGS=/C 1252",
            "-DASSIMP_BUILD_ALL_IMPORTERS_BY_DEFAULT=OFF", "-DASSIMP_BUILD_FBX_IMPORTER=ON", "-DASSIMP_BUILD_OBJ_IMPORTER=ON",
            "-DASSIMP_BUILD_GLTF_IMPORTER=ON", "-DASSIMP_BUILD_ALL_EXPORTERS_BY_DEFAULT=OFF", "-DASSIMP_BUILD_ZLIB=ON", "-DASSIMP_BUILD_MINIZIP=ON",
            "-DUNZIP_FOUND=OFF", "-DZLIB_FOUND=OFF")
        run("cmake", "--build", BUILD / "assimp-build", "--parallel", args.jobs)
        run("cmake", "--install", BUILD / "assimp-build")

    source = bootstrap.DEPS / "remix"
    bootstrap.materials(source)
    vulkan = bootstrap.DEPS / "godot/thirdparty/vulkan/include"
    run("cmake", "-S", ROOT, "-B", BUILD / "editor", *common, f"-Dpxr_DIR={deps / 'usd'}", f"-DTBB_DIR={deps / 'tbb/lib/cmake/TBB'}",
        f"-Dassimp_DIR={next((assimp / 'lib/cmake').glob('assimp*'))}", f"-DCMAKE_FIND_ROOT_PATH={deps / 'usd'};{deps / 'tbb'};{assimp};{deps / 'prefix'};{vulkan.parent}",
        f"-DVulkan_INCLUDE_DIR={vulkan}", f"-DVulkan_LIBRARY={deps / 'prefix/lib/vulkan-1.lib'}",
        f"-DGODOT_CPP_DIR={bootstrap.DEPS / 'godot-cpp'}", f"-DREMIX_SOURCE_DIR={source}", f"-DREMIX_PLUS_INCLUDE_DIR={plus / 'public/include'}",
        f"-DREMIX_EDITOR_TESTS={'ON' if args.test else 'OFF'}")
    run("cmake", "--build", BUILD / "editor", "--parallel", args.jobs)

    # This checkout's application, but for what is built or personal.
    run("rsync", "-a", "--delete", "--exclude=/bin", "--exclude=/.godot", "--exclude=*.log", "--exclude=/mod.usda", "--exclude=/test.usda",
        "--exclude=/metrics.txt", "--exclude=/openremix", f"{ROOT / 'app'}/", f"{package / 'app'}/")
    # OpenUSD's DLLs as a set: the extension takes them from the build it was linked with.
    libraries = [*(deps / "usd/lib").glob("*.dll"), *(deps / "tbb").rglob("tbb*.dll"), *(assimp / "bin").glob("*.dll"),
                 BUILD / "editor/remix-editor-cli.exe", ROOT / "app/bin/remix_editor.dll"]
    for path in libraries:
        newer_copy(path, package / "app/bin" / path.name)
    shutil.copytree(deps / "usd/lib/usd", package / "app/bin/usd", dirs_exist_ok=True)
    for name in ["remix-renderer.exe", "remix-renderer-plus.exe"]:
        newer_copy(BUILD / "editor" / name, package / "build" / name)
    if args.openremix_runtime:
        run("rsync", "-a", "--exclude=*.pdb", f"{args.openremix_runtime.resolve()}/", f"{package / 'runtime/openremix'}/")
    if args.remix_plus_runtime:
        run("rsync", "-a", "--exclude=*.pdb", "--exclude=rtx-remix", f"{args.remix_plus_runtime.resolve()}/", f"{package / 'runtime/remix-plus'}/")
    print(f"Updated {package}: scripts/run_windows.sh")
    if args.test:
        tests = sorted((BUILD / "editor").glob("*_tests.exe"))
        environment = dict(os.environ, WINEDEBUG="-all", WINEPREFIX=str(BUILD / "wine"), WINEPATH=";".join(
            "Z:" + str(path).replace("/", "\\") for path in [package / "app/bin", package / "build"]))
        failed = []
        for test in tests:
            result = subprocess.run(["wine", str(test)], env=environment, capture_output=True, text=True, errors="replace", timeout=300)
            print(f"{test.stem:32} {'ok' if result.returncode == 0 else 'FAILED ' + (result.stderr or result.stdout).strip()[-300:]}", flush=True)
            if result.returncode:
                failed.append(test.stem)
        sys.exit(bool(failed))


if __name__ == "__main__":
    main()
