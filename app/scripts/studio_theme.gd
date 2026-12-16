extends RefCounted

static func create() -> Theme:
	var skin := Theme.new()
	skin.default_font_size = 13
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("1b2530")
	panel.set_corner_radius_all(3)
	panel.content_margin_left = 6; panel.content_margin_right = 6
	panel.content_margin_top = 3; panel.content_margin_bottom = 3
	var hover := panel.duplicate(); hover.bg_color = Color("2c414e")
	var active := panel.duplicate(); active.bg_color = Color("236354")
	var focus := panel.duplicate(); focus.bg_color = Color.TRANSPARENT
	focus.set_border_width_all(1); focus.border_color = Color("70d9c0")
	for type in ["Button", "OptionButton", "MenuButton", "CheckButton", "CheckBox", "ColorPickerButton"]:
		skin.set_stylebox("normal", type, panel)
		skin.set_stylebox("hover", type, hover)
		skin.set_stylebox("pressed", type, active)
		skin.set_stylebox("hover_pressed", type, active)
		skin.set_stylebox("disabled", type, panel)
		skin.set_stylebox("focus", type, focus)
		skin.set_color("font_color", type, Color("deebf0"))
	var field := panel.duplicate(); field.bg_color = Color("11151a")
	for type in ["LineEdit", "SpinBox"]:
		skin.set_stylebox("normal", type, field)
		skin.set_stylebox("read_only", type, field)
	skin.set_color("font_color", "Label", Color("c3d1df"))
	for type in ["HBoxContainer", "VBoxContainer", "GridContainer", "HFlowContainer", "VFlowContainer"]:
		for constant in ["separation", "h_separation", "v_separation"]:
			skin.set_constant(constant, type, 4)
	skin.set_constant("v_separation", "Tree", 2)
	skin.set_constant("v_separation", "ItemList", 4)
	_style_graph(skin)
	return skin

static func _style_graph(skin: Theme) -> void:
	# GraphEdit canvas: dark calm backdrop with subtle grid and crisp selection box.
	var canvas := StyleBoxFlat.new()
	canvas.bg_color = Color("0f141a")
	skin.set_stylebox("panel", "GraphEdit", canvas)
	skin.set_color("grid_major", "GraphEdit", Color(1.0, 1.0, 1.0, 0.07))
	skin.set_color("grid_minor", "GraphEdit", Color(1.0, 1.0, 1.0, 0.025))
	skin.set_color("selection_fill", "GraphEdit", Color(0.44, 0.85, 0.75, 0.16))
	skin.set_color("selection_stroke", "GraphEdit", Color("70d9c0"))
	skin.set_color("connection_hover_tint_color", "GraphEdit", Color("70d9c0"))
	skin.set_color("connection_rim_color", "GraphEdit", Color("0b0f14"))

	# GraphNode card: solid opaque body so the canvas grid never bleeds through.
	var node_body := StyleBoxFlat.new()
	node_body.bg_color = Color("1a222c")
	node_body.border_color = Color("364759")
	node_body.border_width_left = 1
	node_body.border_width_right = 1
	node_body.border_width_bottom = 1
	node_body.border_width_top = 0
	node_body.corner_radius_bottom_left = 6
	node_body.corner_radius_bottom_right = 6
	node_body.content_margin_left = 14
	node_body.content_margin_right = 14
	node_body.content_margin_top = 8
	node_body.content_margin_bottom = 10
	node_body.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	node_body.shadow_size = 6
	node_body.shadow_offset = Vector2(0, 3)

	var node_body_sel := node_body.duplicate()
	node_body_sel.bg_color = Color("1f2936")
	node_body_sel.border_color = Color("70d9c0")
	node_body_sel.border_width_left = 2
	node_body_sel.border_width_right = 2
	node_body_sel.border_width_bottom = 2
	node_body_sel.shadow_color = Color(0.0, 0.0, 0.0, 0.6)

	var node_title := StyleBoxFlat.new()
	node_title.bg_color = Color("263445")
	node_title.border_color = Color("364759")
	node_title.border_width_left = 1
	node_title.border_width_right = 1
	node_title.border_width_top = 2
	node_title.border_width_bottom = 1
	node_title.corner_radius_top_left = 6
	node_title.corner_radius_top_right = 6
	node_title.content_margin_left = 14
	node_title.content_margin_right = 14
	node_title.content_margin_top = 6
	node_title.content_margin_bottom = 6

	var node_title_sel := node_title.duplicate()
	node_title_sel.bg_color = Color("2d4054")
	node_title_sel.border_color = Color("70d9c0")
	node_title_sel.border_width_left = 2
	node_title_sel.border_width_right = 2
	node_title_sel.border_width_top = 2

	var slot_box := StyleBoxEmpty.new()
	skin.set_stylebox("panel", "GraphNode", node_body)
	skin.set_stylebox("panel_selected", "GraphNode", node_body_sel)
	skin.set_stylebox("titlebar", "GraphNode", node_title)
	skin.set_stylebox("titlebar_selected", "GraphNode", node_title_sel)
	skin.set_stylebox("slot", "GraphNode", slot_box)
	skin.set_constant("separation", "GraphNode", 6)
	skin.set_constant("port_h_offset", "GraphNode", 2)
	skin.set_color("font_color", "GraphNodeTitleLabel", Color("f0f6fc"))
	skin.set_font_size("font_size", "GraphNodeTitleLabel", 13)

	# GraphFrame: translucent grouping card with clear title bar.
	var frame_body := StyleBoxFlat.new()
	frame_body.bg_color = Color(0.14, 0.20, 0.27, 0.35)
	frame_body.border_color = Color("3e5266")
	frame_body.set_border_width_all(1)
	frame_body.set_corner_radius_all(6)
	frame_body.content_margin_left = 10
	frame_body.content_margin_right = 10
	frame_body.content_margin_top = 8
	frame_body.content_margin_bottom = 10
	var frame_body_sel := frame_body.duplicate()
	frame_body_sel.border_color = Color("70d9c0")
	frame_body_sel.set_border_width_all(2)
	var frame_title := StyleBoxFlat.new()
	frame_title.bg_color = Color(0.18, 0.25, 0.34, 0.85)
	frame_title.corner_radius_top_left = 6
	frame_title.corner_radius_top_right = 6
	frame_title.content_margin_left = 10
	frame_title.content_margin_right = 10
	frame_title.content_margin_top = 5
	frame_title.content_margin_bottom = 5
	skin.set_stylebox("panel", "GraphFrame", frame_body)
	skin.set_stylebox("panel_selected", "GraphFrame", frame_body_sel)
	skin.set_stylebox("titlebar", "GraphFrame", frame_title)
	skin.set_stylebox("titlebar_selected", "GraphFrame", frame_title)
	skin.set_color("font_color", "GraphFrameTitleLabel", Color("e6f0f8"))

static func apply_scale(window: Window, factor: float) -> void:
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	window.content_scale_size = Vector2i.ZERO
	window.content_scale_factor = factor if is_finite(factor) and factor > 0 else 1.0
