# Testing and Golden Checks

OpenToolkit ships fast headless C++ unit tests, Godot UI smoke tests, golden USD regression checks, and optional live GPU viewport tests.

## Running the Test Suite

```sh
python scripts/bootstrap.py test
```

Before running headless Godot tests on a fresh checkout, `bootstrap.py` imports the Godot project once (`--headless --import --quit`) so `remix_editor.gdextension` is registered in `app/.godot/`.

## C++ & Logic Test Suites

- **`golden_tests`**: Compares the serialized scene JSON and exported `mod.usda` of every test fixture against `tests/fixtures/golden/`.
  - To refresh golden baselines on a commit that does not intentionally alter authoring output, run `golden_tests --record`, then reconfigure CMake.
- **`remix_plus_submission_tests`**: Built when `REMIX_PLUS_INCLUDE_DIR` is supplied; verifies every struct chained by `remix-renderer-plus` without needing a GPU (runs under Wine on Linux).
- **`logic_tests`**: Verifies NVIDIA's upstream sample mod (`tests/fixtures/logic/upstream`) round-trips byte-for-byte, every Logic op undoes and redoes to identical USD text, and every parser rule in `tests/fixtures/logic/rules.usda` is reported.
- **`logic_model_tests`**: Tests the Remix Logic validator directly without OpenUSD.
- **`plus_coverage_tests`**: Verifies schema coverage, tooltips, defaults, and renderer capability metadata for all Remix Plus material, mesh, and light fields.

## Headless Godot UI & GPU Smoke Tests

`app/tests/` contains headless GDScript smoke tests covering authoring UI (`authoring_ui_smoke.gd`), Remix Logic UI (`logic_editor_test.gd`), gizmos, camera controls, layer panel, asset catalog, multiple captures, and OpenRemix.

For live GPU verification of the Remix Plus viewport and Linux Wine frame relay:

```sh
python scripts/bootstrap.py gpu-test
```

This runs:

- **`app/tests/remix_plus_viewport_smoke.gd`**: Confirms shared frames arrive in the viewport and that editing an Energy-Conserving BSDF input (fuzz) visibly changes the rendered image.
- **`app/tests/remix_plus_handover_stress.gd`**: Exercises rapid per-frame material edits, bursts of edits, output resolution changes, and worker restarts in one continuous session.
