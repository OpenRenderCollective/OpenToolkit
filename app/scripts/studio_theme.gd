extends RefCounted

# Pro DCC dark graphite theme (inspired by Substance 3D / Unreal / Blender):
# - Neutral charcoal surfaces (#181818 / #212121 / #292929) keep PBR materials color-accurate.
# - Flat borderless toolbar buttons and clean toggles eliminate "box-around-every-widget" clutter.
# - Thin custom scrollbars and crisp 2-3px geometry replace Godot's default controls.
static func create() -> Theme:
	var skin := Theme.new()
	skin.default_font_size = 12

	# Standard buttons: subtle surface, crisp hover, no heavy borders at rest.
	var btn := StyleBoxFlat.new()
	btn.bg_color = Color("2b2b2b")
	btn.border_color = Color("363636")
	btn.set_border_width_all(1)
	btn.set_corner_radius_all(3)
	btn.content_margin_left = 7; btn.content_margin_right = 7
	btn.content_margin_top = 3; btn.content_margin_bottom = 3

	var btn_hover := btn.duplicate()
	btn_hover.bg_color = Color("383838")
	btn_hover.border_color = Color("4c4c4c")

	var btn_active := btn.duplicate()
	btn_active.bg_color = Color("1f67bd")
	btn_active.border_color = Color("3d94f5")

	var btn_disabled := StyleBoxFlat.new()
	btn_disabled.bg_color = Color("222222")
	btn_disabled.border_color = Color("2a2a2a")
	btn_disabled.set_border_width_all(1)
	btn_disabled.set_corner_radius_all(3)
	btn_disabled.content_margin_left = 7; btn_disabled.content_margin_right = 7
	btn_disabled.content_margin_top = 3; btn_disabled.content_margin_bottom = 3

	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("378ef0")
	focus.set_border_width_all(1)
	focus.set_corner_radius_all(3)

	for type in ["Button", "OptionButton", "MenuButton", "ColorPickerButton"]:
		skin.set_stylebox("normal", type, btn)
		skin.set_stylebox("hover", type, btn_hover)
		skin.set_stylebox("pressed", type, btn_active)
		skin.set_stylebox("hover_pressed", type, btn_active)
		skin.set_stylebox("disabled", type, btn_disabled)
		skin.set_stylebox("focus", type, focus)
		skin.set_color("font_color", type, Color("e0e0e0"))
		skin.set_color("font_hover_color", type, Color("ffffff"))
		skin.set_color("font_pressed_color", type, Color("ffffff"))
		skin.set_color("font_disabled_color", type, Color("5e5e5e"))

	# CheckButton & CheckBox: clean borderless toggles (no double-box wrapper!).
	var toggle_empty := StyleBoxEmpty.new()
	toggle_empty.content_margin_left = 3; toggle_empty.content_margin_right = 3
	toggle_empty.content_margin_top = 2; toggle_empty.content_margin_bottom = 2
	var toggle_hover := StyleBoxFlat.new()
	toggle_hover.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	toggle_hover.set_corner_radius_all(3)
	toggle_hover.content_margin_left = 3; toggle_hover.content_margin_right = 3
	toggle_hover.content_margin_top = 2; toggle_hover.content_margin_bottom = 2
	for type in ["CheckButton", "CheckBox"]:
		skin.set_stylebox("normal", type, toggle_empty)
		skin.set_stylebox("pressed", type, toggle_empty)
		skin.set_stylebox("disabled", type, toggle_empty)
		skin.set_stylebox("hover", type, toggle_hover)
		skin.set_stylebox("hover_pressed", type, toggle_hover)
		skin.set_stylebox("focus", type, focus)
		skin.set_color("font_color", type, Color("d4d4d4"))
		skin.set_color("font_hover_color", type, Color("ffffff"))
		skin.set_color("font_pressed_color", type, Color("ffffff"))
		skin.set_color("font_disabled_color", type, Color("5e5e5e"))

	# Recessed dark inputs for LineEdit & SpinBox.
	var field := StyleBoxFlat.new()
	field.bg_color = Color("161616")
	field.border_color = Color("343434")
	field.set_border_width_all(1)
	field.set_corner_radius_all(3)
	field.content_margin_left = 6; field.content_margin_right = 6
	field.content_margin_top = 3; field.content_margin_bottom = 3
	var field_focus := field.duplicate()
	field_focus.border_color = Color("378ef0")
	for type in ["LineEdit", "SpinBox"]:
		skin.set_stylebox("normal", type, field)
		skin.set_stylebox("read_only", type, btn_disabled)
		skin.set_stylebox("focus", type, field_focus)
		skin.set_color("font_color", type, Color("eaeaea"))
		skin.set_color("font_placeholder_color", type, Color("666666"))

	skin.set_color("font_color", "Label", Color("cccccc"))
	for type in ["HBoxContainer", "VBoxContainer", "GridContainer", "HFlowContainer", "VFlowContainer"]:
		for constant in ["separation", "h_separation", "v_separation"]:
			skin.set_constant(constant, type, 4)

	_style_scrollbars(skin)
	_style_panels_and_lists(skin)
	_style_graph(skin)
	return skin

static func _style_scrollbars(skin: Theme) -> void:
	# Sleek thin scrollbars instead of Godot's thick light-grey defaults.
	var track := StyleBoxFlat.new()
	track.bg_color = Color("171717")
	track.content_margin_left = 2; track.content_margin_right = 2
	track.content_margin_top = 2; track.content_margin_bottom = 2
	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color("3d3d3d")
	grabber.set_corner_radius_all(3)
	var grabber_hi := grabber.duplicate(); grabber_hi.bg_color = Color("575757")
	var grabber_pr := grabber.duplicate(); grabber_pr.bg_color = Color("378ef0")
	for type in ["VScrollBar", "HScrollBar"]:
		skin.set_stylebox("scroll", type, track)
		skin.set_stylebox("scroll_focus", type, track)
		skin.set_stylebox("grabber", type, grabber)
		skin.set_stylebox("grabber_highlight", type, grabber_hi)
		skin.set_stylebox("grabber_pressed", type, grabber_pr)

static func _style_panels_and_lists(skin: Theme) -> void:
	# Crisp neutral charcoal dock panels with disciplined 3px geometry.
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("212121")
	surface.border_color = Color("303030")
	surface.set_border_width_all(1)
	surface.set_corner_radius_all(3)
	surface.content_margin_left = 6; surface.content_margin_right = 6
	surface.content_margin_top = 6; surface.content_margin_bottom = 6
	skin.set_stylebox("panel", "PanelContainer", surface)

	var list_panel := StyleBoxFlat.new()
	list_panel.bg_color = Color("1a1a1a")
	list_panel.border_color = Color("2d2d2d")
	list_panel.set_border_width_all(1)
	list_panel.set_corner_radius_all(3)
	list_panel.content_margin_left = 4; list_panel.content_margin_right = 4
	list_panel.content_margin_top = 4; list_panel.content_margin_bottom = 4

	var selected := StyleBoxFlat.new()
	selected.bg_color = Color("1d4573")
	selected.border_color = Color("378ef0")
	selected.border_width_left = 2
	selected.set_corner_radius_all(2)

	var hovered := StyleBoxFlat.new()
	hovered.bg_color = Color("292929")
	hovered.set_corner_radius_all(2)

	skin.set_stylebox("panel", "Tree", list_panel)
	skin.set_stylebox("selected", "Tree", selected)
	skin.set_stylebox("selected_focus", "Tree", selected)
	skin.set_stylebox("hovered", "Tree", hovered)
	skin.set_color("font_color", "Tree", Color("d4d4d4"))
	skin.set_color("font_selected_color", "Tree", Color("ffffff"))
	skin.set_constant("v_separation", "Tree", 3)

	skin.set_stylebox("panel", "ItemList", list_panel)
	skin.set_stylebox("selected", "ItemList", selected)
	skin.set_stylebox("selected_focus", "ItemList", selected)
	skin.set_stylebox("hovered", "ItemList", hovered)
	skin.set_color("font_color", "ItemList", Color("d4d4d4"))
	skin.set_color("font_selected_color", "ItemList", Color("ffffff"))
	skin.set_constant("v_separation", "ItemList", 4)

	# TabContainer / TabBar: sharp Substance-style tabs with electric-blue active indicator.
	var tab_panel := StyleBoxFlat.new()
	tab_panel.bg_color = Color("1e1e1e")
	tab_panel.border_color = Color("303030")
	tab_panel.set_border_width_all(1)
	tab_panel.corner_radius_bottom_left = 3; tab_panel.corner_radius_bottom_right = 3
	tab_panel.corner_radius_top_right = 3
	tab_panel.content_margin_left = 5; tab_panel.content_margin_right = 5
	tab_panel.content_margin_top = 5; tab_panel.content_margin_bottom = 5

	var tab_active := StyleBoxFlat.new()
	tab_active.bg_color = Color("292929")
	tab_active.border_color = Color("378ef0")
	tab_active.border_width_top = 2
	tab_active.corner_radius_top_left = 3; tab_active.corner_radius_top_right = 3
	tab_active.content_margin_left = 14; tab_active.content_margin_right = 14
	tab_active.content_margin_top = 5; tab_active.content_margin_bottom = 5

	var tab_inactive := tab_active.duplicate()
	tab_inactive.bg_color = Color("171717")
	tab_inactive.border_width_top = 0

	var tab_hover := tab_inactive.duplicate()
	tab_hover.bg_color = Color("222222")

	for type in ["TabContainer", "TabBar"]:
		skin.set_stylebox("panel", type, tab_panel)
		skin.set_stylebox("tab_selected", type, tab_active)
		skin.set_stylebox("tab_unselected", type, tab_inactive)
		skin.set_stylebox("tab_hovered", type, tab_hover)
		skin.set_color("font_selected_color", type, Color("ffffff"))
		skin.set_color("font_unselected_color", type, Color("858585"))
		skin.set_color("font_hovered_color", type, Color("d4d4d4"))

	# Popup menus (Add light, OptionButton dropdowns)
	var popup := StyleBoxFlat.new()
	popup.bg_color = Color("242424")
	popup.border_color = Color("3d3d3d")
	popup.set_border_width_all(1)
	popup.set_corner_radius_all(4)
	popup.content_margin_left = 4; popup.content_margin_right = 4
	popup.content_margin_top = 4; popup.content_margin_bottom = 4
	skin.set_stylebox("panel", "PopupMenu", popup)
	skin.set_stylebox("hover", "PopupMenu", selected)
	skin.set_color("font_color", "PopupMenu", Color("e0e0e0"))
	skin.set_color("font_hover_color", "PopupMenu", Color("ffffff"))

	var vsep := StyleBoxLine.new()
	vsep.color = Color("383838"); vsep.thickness = 1; vsep.vertical = true
	skin.set_stylebox("separator", "VSeparator", vsep)
	skin.set_constant("separation", "VSeparator", 8)
	var hsep := StyleBoxLine.new()
	hsep.color = Color("303030"); hsep.thickness = 1
	skin.set_stylebox("separator", "HSeparator", hsep)
	skin.set_constant("separation", "HSeparator", 6)
	skin.set_constant("separation", "HSplitContainer", 6)
	skin.set_constant("separation", "VSplitContainer", 6)

static func _style_graph(skin: Theme) -> void:
	# GraphEdit canvas: neutral dark graphite so colored wires and node headers pop cleanly.
	var canvas := StyleBoxFlat.new()
	canvas.bg_color = Color("151515")
	skin.set_stylebox("panel", "GraphEdit", canvas)
	skin.set_color("grid_major", "GraphEdit", Color(1.0, 1.0, 1.0, 0.06))
	skin.set_color("grid_minor", "GraphEdit", Color(1.0, 1.0, 1.0, 0.02))
	skin.set_color("selection_fill", "GraphEdit", Color(0.21, 0.56, 0.94, 0.16))
	skin.set_color("selection_stroke", "GraphEdit", Color("378ef0"))
	skin.set_color("connection_hover_tint_color", "GraphEdit", Color("4ea3ff"))
	skin.set_color("connection_rim_color", "GraphEdit", Color("0e0e0e"))

	var node_body := StyleBoxFlat.new()
	node_body.bg_color = Color("232323")
	node_body.border_color = Color("3c3c3c")
	node_body.border_width_left = 1
	node_body.border_width_right = 1
	node_body.border_width_bottom = 1
	node_body.border_width_top = 0
	node_body.corner_radius_bottom_left = 5
	node_body.corner_radius_bottom_right = 5
	node_body.content_margin_left = 14
	node_body.content_margin_right = 14
	node_body.content_margin_top = 8
	node_body.content_margin_bottom = 10
	node_body.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	node_body.shadow_size = 7
	node_body.shadow_offset = Vector2(0, 3)

	var node_body_sel := node_body.duplicate()
	node_body_sel.bg_color = Color("282828")
	node_body_sel.border_color = Color("378ef0")
	node_body_sel.border_width_left = 2
	node_body_sel.border_width_right = 2
	node_body_sel.border_width_bottom = 2
	node_body_sel.shadow_color = Color(0.0, 0.0, 0.0, 0.65)

	var node_title := StyleBoxFlat.new()
	node_title.bg_color = Color("303030")
	node_title.border_color = Color("444444")
	node_title.border_width_left = 1
	node_title.border_width_right = 1
	node_title.border_width_top = 3
	node_title.border_width_bottom = 1
	node_title.corner_radius_top_left = 5
	node_title.corner_radius_top_right = 5
	node_title.content_margin_left = 14
	node_title.content_margin_right = 14
	node_title.content_margin_top = 6
	node_title.content_margin_bottom = 6

	var node_title_sel := node_title.duplicate()
	node_title_sel.bg_color = Color("393939")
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
	frame_body.set_corner_radius_all(5)
	frame_body.content_margin_left = 10; frame_body.content_margin_right = 10
	frame_body.content_margin_top = 8; frame_body.content_margin_bottom = 10
	var frame_body_sel := frame_body.duplicate()
	frame_body_sel.border_color = Color("378ef0")
	frame_body_sel.set_border_width_all(2)
	var frame_title := StyleBoxFlat.new()
	frame_title.bg_color = Color(0.24, 0.24, 0.24, 0.88)
	frame_title.corner_radius_top_left = 5; frame_title.corner_radius_top_right = 5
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
