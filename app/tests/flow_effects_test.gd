extends SceneTree

# Fire, smoke and steam in the app: the menu's commands, markers, picking, the
# guide, and what the viewport's renderer is sent.
var failures := 0
var app: Control

func check(condition: bool, message: String) -> void:
	if not condition: push_error(message); failures += 1

func settle() -> void:
	for i in range(3): await process_frame

func _initialize() -> void: run.call_deferred()

func run() -> void:
	root.size = Vector2i(1600, 1000)
	app = load("res://main.tscn").instantiate(); root.add_child(app)
	app.render_toggle.button_pressed = false
	var directory: String = app.root_directory.path_join(".work/flow_effects/" + str(Time.get_ticks_usec()))
	app._command({"op": "create", "capture": app.root_directory.path_join("tests/fixtures/capture.usda"), "path": directory.path_join("project.usda")})
	await settle()
	check(app.last_scene.get("emitters", []).is_empty(), "A new project has no effects")
	app._spawn_effect("fire")
	await settle()
	var fire: String = app.selection
	check(fire.ends_with("/Fire") and app.last_scene.emitters.size() == 1, "Add effect must make a fire and select it")
	check(app._is_effect(fire) and app.viewport.gizmo.effect, "A selected fire must be known as an effect")
	check(app.viewport.gizmo.light_guide.type == "Effect" and app.viewport.gizmo.light_guide.radius > 0, "A selected effect must show its size")
	check(not app.viewport.gizmo.begin_modal(app.viewport.TransformGizmo.KeyboardTransform.Kind.AIM, Vector2.ZERO), "An effect has nothing to aim")
	var pose: Transform3D = app.viewport.TransformGizmo.from_array(app.last_scene.emitters[0].transform)
	check(pose.basis.is_equal_approx(Basis.IDENTITY), "A new fire must stand upright")
	app.viewport.frame_selection()
	check(app.viewport._pick(app.viewport._project(pose.origin)) == fire, "Clicking an effect's marker must select it")
	# Another, with the fire selected, stands by itself.
	app._spawn_effect("smoke")
	await settle()
	check(app.last_scene.emitters.size() == 2 and not String(app.selection).begins_with(fire + "/"), "Effects made in a row must not hang from each other")
	app._command({"op": "set_authoring_property", "path": app.selection, "property": "openremix:flow:velocity", "value": [0, 5, 0]})
	await settle()
	check(app.viewport.gizmo.light_guide.velocity == Vector3(0, 5, 0), "The guide must show the way a jet goes")
	check(app.last_scene.emitters.any(func(e): return e.kind == "smoke" and e.velocity == [0.0, 5.0, 0.0]), "A quick update must carry edited effects")
	# On a captured mesh, on every instance of it.
	app._select("/RootNode/instances/inst_0123456789ABCDEF_1")
	app._spawn_effect("steam")
	await settle()
	check(app.last_scene.emitters.filter(func(e): return e.kind == "steam").size() == 2, "Steam on a captured mesh must be on all its instances")
	app._command({"op": "undo"}); await settle()
	check(app.last_scene.emitters.size() == 2, "Undo must take the steam away")
	app.renderer.stop_worker()
	print("Flow effects UI: " + ("failed" if failures else "passed"))
	quit(1 if failures else 0)
