#!/usr/bin/env python3
"""Package an existing Windows build with prebuilt OpenRemix and Remix Plus runtimes.

The runtimes are downloaded from the releases in runtimes.lock.json, not built.
OpenRemix publishes only a rolling nightly, so its entry has no sha256: the
digest GitHub lists for it is checked, and build-info.json records what was used."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import urllib.request
import zipfile

import bootstrap
from package_portable import component_notices, copy, copy_application

ROOT = Path(__file__).resolve().parents[1]
DEPS = ROOT / ".work/deps"
DOWNLOADS = ROOT / ".work/downloads"
RUNTIMES = json.loads((ROOT / "runtimes.lock.json").read_text())
LIBRARIES = {"openremix": "remix.dll", "remix-plus": "d3d9.dll"}


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def github(path):
    request = urllib.request.Request("https://api.github.com/repos/" + path, headers={"Accept": "application/vnd.github+json"})
    # Hosted runners share the anonymous rate limit.
    if os.environ.get("GITHUB_TOKEN"):
        request.add_header("Authorization", "Bearer " + os.environ["GITHUB_TOKEN"])
    with urllib.request.urlopen(request) as response:
        return json.load(response)


def download(name):
    """Fetch a runtime's release archive; return its path and what it is."""
    item = RUNTIMES[name]
    repository, tag = item["repository"], item["tag"]
    # A nightly may be replaced between asking for its digest and downloading it.
    for attempt in range(3):
        release = github(f"{repository}/releases/tags/{tag}")
        asset = next((a for a in release["assets"] if a["name"] == item["asset"]), None)
        if asset is None:
            continue
        expected = item.get("sha256") or asset["digest"].removeprefix("sha256:")
        archive = DOWNLOADS / f"{name}-{expected[:12]}.zip"
        if not archive.exists():
            DOWNLOADS.mkdir(parents=True, exist_ok=True)
            partial = archive.with_suffix(".partial")
            print("Downloading", asset["browser_download_url"], flush=True)
            with urllib.request.urlopen(asset["browser_download_url"]) as response, partial.open("wb") as output:
                shutil.copyfileobj(response, output, 1 << 20)
            if sha256(partial) != expected:
                partial.unlink()
                continue
            os.replace(partial, archive)
        elif sha256(archive) != expected:
            raise RuntimeError(f"Checksum mismatch, delete it and try again: {archive}")
        commit = github(f"{repository}/commits/{tag}")["sha"]
        return archive, {"repository": repository, "tag": tag, "title": release["name"], "commit": commit,
                         "asset": item["asset"], "sha256": expected}
    raise RuntimeError(f"Could not download {item['asset']} of {repository} {tag} with the expected checksum")


def extract(archive, target):
    target.mkdir(parents=True)
    with zipfile.ZipFile(archive) as package:
        package.extractall(target, [name for name in package.namelist() if not name.lower().endswith(".pdb")])


def vc_runtime():
    """The redistributable C++ runtime of the Visual Studio environment this runs in."""
    folder = os.environ.get("VCToolsRedistDir")
    found = sorted(Path(folder).glob("x64/Microsoft.VC*.CRT")) if folder else []
    if not found:
        raise RuntimeError("Run this from a Visual Studio x64 developer prompt (VCToolsRedistDir)")
    return list(found[-1].glob("*.dll"))


def package(output, name):
    bundle = output / name
    if bundle.exists():
        raise RuntimeError(f"Move or delete the previous package first: {bundle}")
    workers = [ROOT / "build" / file for file in ("remix-renderer.exe", "remix-renderer-plus.exe")]
    for file in workers:
        if not file.exists():
            raise RuntimeError(f"Missing {file}: python scripts/bootstrap.py editor --remix-plus-source <checkout>")
    runtimes = {runtime: download(runtime) for runtime in LIBRARIES}
    staging = output / (name + ".staging")
    if staging.exists():
        shutil.rmtree(staging)  # Left by a packaging run that failed.
    copy_application(staging)

    # The extension with the DLLs CMake staged beside it. By name: CI also puts a Vulkan loader there.
    libraries = [path for folder in ("usd/lib", "tbb2021/bin", "assimp/bin") for path in (DEPS / folder).glob("*.dll")]
    for path in [ROOT / "app/bin/remix_editor.dll", ROOT / "build/remix-editor-cli.exe", *libraries, *vc_runtime()]:
        copy(path, staging / "app/bin" / path.name)
    shutil.copytree(DEPS / "usd/lib/usd", staging / "app/bin/usd")
    # The editor looks for its workers in build/ beside app/, as in a checkout.
    for path in [*workers, *vc_runtime()]:
        copy(path, staging / "build" / path.name)
    engine = bootstrap.godot_binary()
    engine = engine.with_name(engine.name.replace(".console.exe", ".exe"))
    copy(engine, staging / "bin/OpenToolkit.exe")
    copy(engine.with_suffix(".console.exe"), staging / "bin/OpenToolkit.console.exe")

    for runtime, (archive, _) in runtimes.items():
        extract(archive, staging / "runtime" / runtime)
        if not (staging / "runtime" / runtime / LIBRARIES[runtime]).is_file():
            raise RuntimeError(f"No {LIBRARIES[runtime]} in {archive}")

    copy(ROOT / "scripts/portable/OpenToolkit.cmd", staging / "OpenToolkit.cmd")
    copy(ROOT / "scripts/portable/README-windows.txt", staging / "README.txt")
    # CI's dependency cache holds the built libraries only: archive() fetches the sources' notices.
    component_notices(staging, {
        "godot": DEPS / "godot", "godot-cpp": DEPS / "godot-cpp", "OpenUSD": bootstrap.archive("usd"),
        "oneTBB": bootstrap.archive("tbb2021"), "assimp": bootstrap.archive("assimp"),
        "json": ROOT / "build/_deps/json-src", "remix": DEPS / "remix"})
    commit = runtimes["openremix"][1]["commit"]
    for file in ("LICENSE", "ThirdPartyLicenses.txt"):
        url = f"https://raw.githubusercontent.com/{RUNTIMES['openremix']['repository']}/{commit}/{file}"
        with urllib.request.urlopen(url) as response:
            path = staging / "licenses/openremix" / file
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(response.read())
    copy(ROOT / "THIRD_PARTY.md", staging / "licenses/THIRD_PARTY.md")
    shutil.copytree(ROOT / "patches", staging / "licenses/source-patches")

    def git(*args):
        return subprocess.check_output(["git", "-C", str(ROOT), *args], text=True).strip()

    (staging / "build-info.json").write_text(json.dumps({
        "platform": "windows-x86_64", "source_revision": git("rev-parse", "HEAD"),
        "source_modified": bool(git("status", "--porcelain", "--untracked-files=no")),
        "runtimes": {runtime: info for runtime, (_, info) in runtimes.items()},
        "dependencies": bootstrap.LOCK}, indent=2) + "\n")
    os.replace(staging, bundle)
    size = sum(path.stat().st_size for path in bundle.rglob("*") if path.is_file())
    print(f"Created {bundle} ({size / 1024**2:.0f} MiB)")
    for runtime, (_, info) in runtimes.items():
        print(f"  {runtime}: {info['title']} ({info['commit'][:8]})")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "dist")
    parser.add_argument("--name", default="OpenToolkit-windows-x86_64")
    args = parser.parse_args()
    if sys.platform != "win32":
        parser.error("On Linux, use scripts/package_portable.py")
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*", args.name):
        parser.error("--name must be a simple directory name")
    package(args.output.resolve(), args.name)


if __name__ == "__main__":
    try:
        main()
    except RuntimeError as error:
        print(error, file=sys.stderr)
        sys.exit(1)
