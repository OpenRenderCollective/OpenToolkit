extends "res://tests/openremix_flow_smoke.gd"

# The same fire and steam in Remix Plus, whose runtime must have rtx.flow.enable.

func settings() -> void:
	runtime = "Remix Plus"
	app.render_settings.select_renderer("remix")
	app.render_settings.save_settings({"upscaler": "none", "width": 640, "height": 360})
