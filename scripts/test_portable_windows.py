#!/usr/bin/env python3
"""Check a Windows package from a copy outside the checkout."""
import argparse
import ctypes
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
LIBRARIES = {"openremix": "remix.dll", "remix": "d3d9.dll"}
FOLDERS = {"openremix": "openremix", "remix": "remix-plus"}


def load(library):
    # As the worker loads a runtime: its folder, then the default folders.
    runtime = ctypes.WinDLL(library, winmode=0x1100)
    runtime.remixapi_InitializeLibrary
    # Skip the runtime's own shutdown.
    sys.stdout.flush()
    os._exit(0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, nargs="?", default=ROOT / "dist/OpenToolkit-windows-x86_64")
    parser.add_argument("--gpu", action="store_true", help="Also render a frame with each runtime, in a window")
    parser.add_argument("--load", help=argparse.SUPPRESS)
    args = parser.parse_args()
    if args.load:
        load(args.load)
    assert not (args.bundle / "data").exists(), "Package contains user settings"
    assert not (args.bundle / "app/bin/vulkan-1.dll").exists(), "The Vulkan loader comes with the GPU driver"
    for folder in ("app/bin", "build"):
        assert (args.bundle / folder / "msvcp140.dll").exists(), f"No C++ runtime in {folder}"
    with tempfile.TemporaryDirectory(prefix="opentoolkit portable test ", ignore_cleanup_errors=True) as temporary:
        directory = Path(temporary).resolve()
        bundle = directory / "moved package"
        shutil.copytree(args.bundle, bundle)
        shutil.copy(ROOT / "scripts/portable/smoke.gd", directory / "smoke.gd")
        system = Path(os.environ["SystemRoot"])
        environment = {key: value for key, value in os.environ.items()
                       if not key.startswith(("REMIX_", "OPENREMIX_", "PXR_"))}
        environment["PATH"] = os.pathsep.join([str(system / "System32"), str(system)])
        if not (system / "System32/vulkan-1.dll").exists():
            # Hosted runners have no GPU driver, which brings the loader.
            loader = Path(os.environ["VULKAN_SDK"]) / "bin/vulkan-1.dll"
            for folder in ("app/bin", "runtime/openremix", "runtime/remix-plus"):
                shutil.copy(loader, bundle / folder)
        for renderer, library in LIBRARIES.items():
            subprocess.run([sys.executable, __file__, "--load", str(bundle / "runtime" / FOLDERS[renderer] / library)],
                           env=environment, cwd=directory, check=True, timeout=120)
            print(f"{renderer} runtime loads: PASS", flush=True)
        runs = [("headless", "remix")] + [("gpu", renderer) for renderer in LIBRARIES if args.gpu]
        for mode, renderer in runs:
            project = directory / f"{mode} {renderer}"
            project.mkdir()
            shutil.copy(ROOT / "tests/fixtures/capture.usda", project)
            environment["REMIX_STUDIO_PORTABLE_TEST_DIR"] = project.as_posix()
            environment["REMIX_STUDIO_TEST_RENDERER"] = renderer
            script = ["--script", (directory / "smoke.gd").as_posix()]
            if mode == "headless":
                command = [str(bundle / "OpenToolkit.cmd"), "--headless", *script]
            else:  # The launcher does not wait for a windowed editor.
                environment["OPENREMIX_RUNTIME_PATH"] = str(bundle / "runtime/openremix/remix.dll")
                environment["REMIX_RUNTIME_PATH"] = str(bundle / "runtime/remix-plus/d3d9.dll")
                command = [str(bundle / "bin/OpenToolkit.console.exe"), "--path", str(bundle / "app"), *script]
            result = subprocess.run(command, env=environment, cwd=directory, text=True, encoding="utf-8", errors="replace",
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=660)
            if result.returncode != 0 or "PASS" not in result.stdout:
                sys.exit(f"{mode} {renderer} failed ({result.returncode}):\n{result.stdout[-6000:]}")
            print(f"{mode} {renderer}: PASS", flush=True)
            print("  " + next(line for line in result.stdout.splitlines() if "PASS" in line)[:300])


if __name__ == "__main__":
    main()
