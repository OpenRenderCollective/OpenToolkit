extends SceneTree

# OpenRemix shows a fire and steam authored in the inspector: the fire glows and
# moves, and turning both off takes them away.
const Settings = preload("res://scripts/render_settings.gd")
var app: Control
var directory: String
var deadline := 0
var frames := 0
var runtime := "OpenRemix"

func _initialize() -> void: run.call_deferred()

func fail(message: String) -> void:
	push_error(message); app.renderer.stop_worker(); quit(1)

func wait_frames(count: int) -> Image:
	var target := frames + count
	while frames < target:
		if Time.get_ticks_msec() > deadline: return null
		await process_frame
	await RenderingServer.frame_post_draw
	return app.renderer.frame_texture.get_image() if app.renderer.frame_texture else null

func lit(image: Image) -> int:
	var count := 0
	for y in range(0, image.get_height(), 2): for x in range(0, image.get_width(), 2):
		if image.get_pixel(x, y).get_luminance() > 0.1: count += 1
	return count

# Pixels that glow like fire, and how many differ from another picture.
func fiery(image: Image) -> int:
	var count := 0
	for y in range(0, image.get_height(), 2): for x in range(0, image.get_width(), 2):
		var c := image.get_pixel(x, y)
		if c.r > 0.5 and c.r > c.b * 1.3: count += 1
	return count

func different(a: Image, b: Image) -> int:
	var count := 0
	for y in range(0, a.get_height(), 2): for x in range(0, a.get_width(), 2):
		if absf(a.get_pixel(x, y).get_luminance() - b.get_pixel(x, y).get_luminance()) > 0.04: count += 1
	return count

func settings() -> void:
	app.render_settings.select_renderer("openremix")
	app.render_settings.save_settings({"backend": "pathtrace", "upscaler": "none", "ray_reconstruction": false, "width": 640, "height": 360})

func run() -> void:
	directory = ProjectSettings.globalize_path("res://../.work/openremix-flow/%d" % Time.get_ticks_usec())
	deadline = Time.get_ticks_msec() + 900000
	app = load("res://main.tscn").instantiate()
	app.render_settings = Settings.new(directory.path_join("settings.json"))
	settings()
	root.add_child(app)
	app.renderer.response_received.connect(func(value: Dictionary): if not value.get("ok", false): fail(str(value)))
	app.renderer.frame_presented.connect(func(_context: Dictionary): frames += 1)
	app._command({"op": "create", "capture": app.root_directory.path_join("tests/fixtures/capture.usda"), "path": directory.path_join("project.usda")})
	app._command({"op": "add_light", "type": "SphereLight", "intensity": 8})
	app._command({"op": "transform", "path": app.selection, "translation": [0, 4, 3]})
	app.viewport.center = Vector3(0, 0.8, 0); app.viewport.distance = 3.5; app.viewport.pitch = 0.25; app.viewport._camera_updated()
	# The renderer compiles its shaders first: wait until the captured plane is lit.
	var before: Image = await wait_frames(60)
	while before != null and lit(before) < 200: before = await wait_frames(60)
	if before == null: fail("No picture"); return
	app._command({"op": "add_flow_emitter", "kind": "fire", "translation": [-0.5, 0.1, 0]})
	var fire: String = app.selection
	app._command({"op": "add_flow_emitter", "kind": "steam", "translation": [0.7, 0.1, 0]})
	var steam: String = app.selection
	app._command({"op": "set_authoring_property", "path": steam, "property": "openremix:flow:velocity", "value": [0, 2, 0]})
	var burning: Image = await wait_frames(300)
	var later: Image = await wait_frames(20)
	if burning == null or later == null: fail("No picture with effects"); return
	burning.save_png(directory.path_join("burning.png")); before.save_png(directory.path_join("before.png"))
	print("Fiery pixels %d before, %d burning; %d differ, %d move" % [fiery(before), fiery(burning), different(before, burning), different(burning, later)])
	if fiery(burning) < fiery(before) + 60: fail("The fire does not show: " + directory); return
	if different(burning, later) < 40: fail("The fire does not move"); return
	for path in [fire, steam]:
		app._command({"op": "set_authoring_property", "path": path, "property": "openremix:flow:enabled", "value": false})
	var out: Image = await wait_frames(700)
	if out == null: fail("No picture after"); return
	out.save_png(directory.path_join("out.png"))
	print("After: %d fiery, %d differ from before" % [fiery(out), different(before, out)])
	if fiery(out) > fiery(before) + 30: fail("A fire turned off still burns"); return
	print(runtime + " effects passed: " + directory)
	app.renderer.stop_worker(); quit(0)
