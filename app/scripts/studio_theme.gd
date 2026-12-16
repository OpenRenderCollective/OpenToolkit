extends RefCounted

# Neutral dark graphite palette inspired by the Substance 3D tool suite:
# neutral charcoal surfaces keep PBR materials and path-traced previews color-accurate,
# while electric blue (#2680eb) drives selection, focus, and primary actions.
static func create() -> Theme:
	var skin := Theme.new()
	skin.default_font_size = 13

	var btn := StyleBoxFlat.new()
	btn.bg_color = Color("2e2e2e")
	btn.border_color = Color("3f3f3f")
	btn.set_border_width_all(1)
	btn.set_corner_radius_all(4)
	btn.content_margin_left = 8; btn.content_margin_right = 8
	btn.content_margin_top = 4; btn.content_margin_bottom = 4

	var btn_hover := btn.duplicate()
	btn_hover.bg_color = Color("3a3a3a")
	btn_hover.border_color = Color("545454")

	var btn_active := btn.duplicate()
	btn_active.bg_color = Color("1f67bd")
	btn_active.border_color = Color("4b97f5")

	var btn_disabled := btn.duplicate()
	btn_disabled.bg_color = Color("222222")
	btn_disabled.border_color = Color("2c2c2c")

	var focus := btn.duplicate()
	focus.bg_color = Color.TRANSPARENT
	focus.set_border_width_all(1)
	focus.border_color = Color("378ef0")

	for type in ["Button", "OptionButton", "MenuButton", "CheckButton", "CheckBox", "ColorPickerButton"]:
		skin.set_stylebox("normal", type, btn)
		skin.set_stylebox("hover", type, btn_hover)
		skin.set_stylebox("pressed", type, btn_active)
		skin.set_stylebox("hover_pressed", type, btn_active)
		skin.set_stylebox("disabled", type, btn_disabled)
		skin.set_stylebox("focus", type, focus)
		skin.set_color("font_color", type, Color("e6e6e6"))
		skin.set_color("font_hover_color", type, Color("ffffff"))
		skin.set_color("font_pressed_color", type, Color("ffffff"))
		skin.set_color("font_disabled_color", type, Color("666666"))

	var field := StyleBoxFlat.new()
	field.bg_color = Color("181818")
	field.border_color = Color("383838")
	field.set_border_width_all(1)
	field.set_corner_radius_all(4)
	field.content_margin_left = 7; field.content_margin_right = 7
	field.content_margin_top = 4; field.content_margin_bottom = 4
	var field_focus := field.duplicate()
	field_focus.border_color = Color("378ef0")
	for type in ["LineEdit", "SpinBox"]:
		skin.set_stylebox("normal", type, field)
		skin.set_stylebox("read_only", type, btn_disabled)
		skin.set_stylebox("focus", type, field_focus)
		skin.set_color("font_color", type, Color("ededed"))
		skin.set_color("font_placeholder_color", type, Color("6e6e6e"))

	skin.set_color("font_color", "Label", Color("d2d2d2"))
	for type in ["HBoxContainer", "VBoxContainer", "GridContainer", "HFlowContainer", "VFlowContainer"]:
		for constant in ["separation", "h_separation", "v_separation"]:
			skin.set_constant(constant, type, 5)

	_style_panels_and_lists(skin)
	_style_graph(skin)
	return skin

static func _style_panels_and_lists(skin: Theme) -> void:
	# Dock panel card surface: neutral charcoal with crisp 1px borders.
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("222222")
	surface.border_color = Color("333333")
	surface.set_border_width_all(1)
	surface.set_corner_radius_all(4)
	surface.content_margin_left = 6; surface.content_margin_right = 6
	surface.content_margin_top = 6; surface.content_margin_bottom = 6
	skin.set_stylebox("panel", "PanelContainer", surface)

	var list_panel := StyleBoxFlat.new()
	list_panel.bg_color = Color("1b1b1b")
	list_panel.border_color = Color("303030")
	list_panel.set_border_width_all(1)
	list_panel.set_corner_radius_all(4)
	list_panel.content_margin_left = 4; list_panel.content_margin_right = 4
	list_panel.content_margin_top = 4; list_panel.content_margin_bottom = 4

	var selected := StyleBoxFlat.new()
	selected.bg_color = Color("1e497a")
	selected.border_color = Color("378ef0")
	selected.border_width_left = 2
	selected.set_corner_radius_all(3)

	var hovered := StyleBoxFlat.new()
	hovered.bg_color = Color("2b2b2b")
	hovered.set_corner_radius_all(3)

	skin.set_stylebox("panel", "Tree", list_panel)
	skin.set_stylebox("selected", "Tree", selected)
	skin.set_stylebox("selected_focus", "Tree", selected)
	skin.set_stylebox("hovered", "Tree", hovered)
	skin.set_color("font_color", "Tree", Color("d8d8d8"))
	skin.set_color("font_selected_color", "Tree", Color("ffffff"))
	skin.set_constant("v_separation", "Tree", 4)

	skin.set_stylebox("panel", "ItemList", list_panel)
	skin.set_stylebox("selected", "ItemList", selected)
	skin.set_stylebox("selected_focus", "ItemList", selected)
	skin.set_stylebox("hovered", "ItemList", hovered)
	skin.set_color("font_color", "ItemList", Color("d8d8d8"))
	skin.set_color("font_selected_color", "ItemList", Color("ffffff"))
	skin.set_constant("v_separation", "ItemList", 5)

	# TabContainer / TabBar: Substance-style dark tabs with crisp blue active top bar.
	var tab_panel := StyleBoxFlat.new()
	tab_panel.bg_color = Color("202020")
	tab_panel.border_color = Color("333333")
	tab_panel.set_border_width_all(1)
	tab_panel.corner_radius_bottom_left = 4; tab_panel.corner_radius_bottom_right = 4
	tab_panel.corner_radius_top_right = 4
	tab_panel.content_margin_left = 6; tab_panel.content_margin_right = 6
	tab_panel.content_margin_top = 6; tab_panel.content_margin_bottom = 6

	var tab_active := StyleBoxFlat.new()
	tab_active.bg_color = Color("2a2a2a")
	tab_active.border_color = Color("378ef0")
	tab_active.border_width_top = 2
	tab_active.corner_radius_top_left = 4; tab_active.corner_radius_top_right = 4
	tab_active.content_margin_left = 14; tab_active.content_margin_right = 14
	tab_active.content_margin_top = 6; tab_active.content_margin_bottom = 6

	var tab_inactive := tab_active.duplicate()
	tab_inactive.bg_color = Color("181818")
	tab_inactive.border_width_top = 0

	var tab_hover := tab_inactive.duplicate()
	tab_hover.bg_color = Color("232323")

	for type in ["TabContainer", "TabBar"]:
		skin.set_stylebox("panel", type, tab_panel)
		skin.set_stylebox("tab_selected", type, tab_active)
		skin.set_stylebox("tab_unselected", type, tab_inactive)
		skin.set_stylebox("tab_hovered", type, tab_hover)
		skin.set_color("font_selected_color", type, Color("ffffff"))
		skin.set_color("font_unselected_color", type, Color("8c8c8c"))
		skin.set_color("font_hovered_color", type, Color("dcdcdc"))

	var vsep := StyleBoxLine.new()
	vsep.color = Color("3a3a3a"); vsep.thickness = 1; vsep.vertical = true
	skin.set_stylebox("separator", "VSeparator", vsep)
	skin.set_constant("separation", "VSeparator", 8)
	var hsep := StyleBoxLine.new()
	hsep.color = Color("333333"); hsep.thickness = 1
	skin.set_stylebox("separator", "HSeparator", hsep)
	skin.set_constant("separation", "HSeparator", 6)
	skin.set_constant("separation", "HSplitContainer", 7)
	skin.set_constant("separation", "VSplitContainer", 7)

static func _style_graph(skin: Theme) -> void:
	# GraphEdit canvas: neutral dark graphite so colored wires and node headers pop cleanly.
	var canvas := StyleBoxFlat.new()
	canvas.bg_color = Color("161616")
	skin.set_stylebox("panel", "GraphEdit", canvas)
	skin.set_color("grid_major", "GraphEdit", Color(1.0, 1.0, 1.0, 0.065))
	skin.set_color("grid_minor", "GraphEdit", Color(1.0, 1.0, 1.0, 0.022))
	skin.set_color("selection_fill", "GraphEdit", Color(0.21, 0.56, 0.94, 0.16))
	skin.set_color("selection_stroke", "GraphEdit", Color("378ef0"))
	skin.set_color("connection_hover_tint_color", "GraphEdit", Color("4ea3ff"))
	skin.set_color("connection_rim_color", "GraphEdit", Color("0e0e0e"))

	var node_body := StyleBoxFlat.new()
	node_body.bg_color = Color("242424")
	node_body.border_color = Color("3e3e3e")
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
	node_body.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	node_body.shadow_size = 7
	node_body.shadow_offset = Vector2(0, 3)

	var node_body_sel := node_body.duplicate()
	node_body_sel.bg_color = Color("292929")
	node_body_sel.border_color = Color("378ef0")
	node_body_sel.border_width_left = 2
	node_body_sel.border_width_right = 2
	node_body_sel.border_width_bottom = 2
	node_body_sel.shadow_color = Color(0.0, 0.0, 0.0, 0.65)

	var node_title := StyleBoxFlat.new()
	node_title.bg_color = Color("323232")
	node_title.border_color = Color("464646")
	node_title.border_width_left = 1
	node_title.border_width_right = 1
	node_title.border_width_top = 3
	node_title.border_width_bottom = 1
	node_title.corner_radius_top_left = 6
	node_title.corner_radius_top_right = 6
	node_title.content_margin_left = 14
	node_title.content_margin_right = 14
	node_title.content_margin_top = 6
	node_title.content_margin_bottom = 6

	var node_title_sel := node_title.duplicate()
	node_title_sel.bg_color = Color("3b3b3b")
	node_title_sel.border_color = Color("378ef0")
	node_title_sel.border_width_left = 2
	node_title_sel.border_width_right = 2
	node_title_sel.border_width_top = 3

	skin.set_stylebox("panel", "GraphNode", node_body)
	skin.set_stylebox("panel_selected", "GraphNode", node_body_sel)
	skin.set_stylebox("titlebar", "GraphNode", node_title)
	skin.set_stylebox("titlebar_selected", "GraphNode", node_title_sel)
	skin.set_stylebox("slot", "GraphNode", StyleBoxEmpty.new())
	skin.set_constant("separation", "GraphNode", 6)
	skin.set_constant("port_h_offset", "GraphNode", 2)
	skin.set_color("font_color", "GraphNodeTitleLabel", Color("f4f4f4"))
	skin.set_font_size("font_size", "GraphNodeTitleLabel", 13)

	var frame_body := StyleBoxFlat.new()
	frame_body.bg_color = Color(0.20, 0.20, 0.20, 0.35)
	frame_body.border_color = Color("484848")
	frame_body.set_border_width_all(1)
	frame_body.set_corner_radius_all(6)
	frame_body.content_margin_left = 10; frame_body.content_margin_right = 10
	frame_body.content_margin_top = 8; frame_body.content_margin_bottom = 10
	var frame_body_sel := frame_body.duplicate()
	frame_body_sel.border_color = Color("378ef0")
	frame_body_sel.set_border_width_all(2)
	var frame_title := StyleBoxFlat.new()
	frame_title.bg_color = Color(0.24, 0.24, 0.24, 0.88)
	frame_title.corner_radius_top_left = 6; frame_title.corner_radius_top_right = 6
	frame_title.content_margin_left = 10; frame_title.content_margin_right = 10
	frame_title.content_margin_top = 5; frame_title.content_margin_bottom = 5
	skin.set_stylebox("panel", "GraphFrame", frame_body)
	skin.set_stylebox("panel_selected", "GraphFrame", frame_body_sel)
	skin.set_stylebox("titlebar", "GraphFrame", frame_title)
	skin.set_stylebox("titlebar_selected", "GraphFrame", frame_title)
	skin.set_color("font_color", "GraphFrameTitleLabel", Color("ededed"))

static func apply_scale(window: Window, factor: float) -> void:
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	window.content_scale_size = Vector2i.ZERO
	window.content_scale_factor = factor if is_finite(factor) and factor > 0 else 1.0
