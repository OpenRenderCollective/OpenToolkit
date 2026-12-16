extends RefCounted

# DxO PhotoLab-inspired high-legibility dark studio theme:
# - 4-step tonal hierarchy (#151515 jet-black headers, #1f1f1f canvas/recessed lists,
#   #2d2d2d mid-dark panels, #3b3b3b tactile buttons) so every region separates effortlessly.
# - Sharp 2px corners and crisp 1px borders give every button an unmistakable, refined silhouette.
# - Calm DxO Cyan-Blue (#2274a5) highlights active tabs, selections, and primary actions.
static func create() -> Theme:
	var skin := Theme.new()
	skin.default_font_size = 13

	# Unified DxO-style buttons: mid-charcoal fill, crisp outline, sharp 2px corners.
	var btn := StyleBoxFlat.new()
	btn.bg_color = Color("3a3a3a")
	btn.border_color = Color("525252")
	btn.set_border_width_all(1)
	btn.set_corner_radius_all(2)
	btn.content_margin_left = 9; btn.content_margin_right = 9
	btn.content_margin_top = 4; btn.content_margin_bottom = 4

	var btn_hover := btn.duplicate()
	btn_hover.bg_color = Color("474747")
	btn_hover.border_color = Color("6a6a6a")

	var btn_active := btn.duplicate()
	btn_active.bg_color = Color("2274a5")
	btn_active.border_color = Color("3694cc")

	var btn_disabled := StyleBoxFlat.new()
	btn_disabled.bg_color = Color("2b2b2b")
	btn_disabled.border_color = Color("383838")
	btn_disabled.set_border_width_all(1)
	btn_disabled.set_corner_radius_all(2)
	btn_disabled.content_margin_left = 9; btn_disabled.content_margin_right = 9
	btn_disabled.content_margin_top = 4; btn_disabled.content_margin_bottom = 4

	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("2b8bc4")
	focus.set_border_width_all(1)
	focus.set_corner_radius_all(2)

	for type in ["Button", "OptionButton", "MenuButton", "ColorPickerButton"]:
		skin.set_stylebox("normal", type, btn)
		skin.set_stylebox("hover", type, btn_hover)
		skin.set_stylebox("pressed", type, btn_active)
		skin.set_stylebox("hover_pressed", type, btn_active)
		skin.set_stylebox("disabled", type, btn_disabled)
		skin.set_stylebox("focus", type, focus)
		skin.set_color("font_color", type, Color("ededed"))
		skin.set_color("font_hover_color", type, Color("ffffff"))
		skin.set_color("font_pressed_color", type, Color("ffffff"))
		skin.set_color("font_disabled_color", type, Color("6e6e6e"))

	# Clean native switches without a heavy outer box.
	var toggle_empty := StyleBoxEmpty.new()
	toggle_empty.content_margin_left = 4; toggle_empty.content_margin_right = 4
	toggle_empty.content_margin_top = 3; toggle_empty.content_margin_bottom = 3
	var toggle_hover := StyleBoxFlat.new()
	toggle_hover.bg_color = Color(1.0, 1.0, 1.0, 0.07)
	toggle_hover.set_corner_radius_all(2)
	toggle_hover.content_margin_left = 4; toggle_hover.content_margin_right = 4
	toggle_hover.content_margin_top = 3; toggle_hover.content_margin_bottom = 3
	for type in ["CheckButton", "CheckBox"]:
		skin.set_stylebox("normal", type, toggle_empty)
		skin.set_stylebox("pressed", type, toggle_empty)
		skin.set_stylebox("disabled", type, toggle_empty)
		skin.set_stylebox("hover", type, toggle_hover)
		skin.set_stylebox("hover_pressed", type, toggle_hover)
		skin.set_stylebox("focus", type, focus)
		skin.set_color("font_color", type, Color("e4e4e4"))
		skin.set_color("font_hover_color", type, Color("ffffff"))
		skin.set_color("font_pressed_color", type, Color("ffffff"))
		skin.set_color("font_disabled_color", type, Color("6e6e6e"))

	# Recessed dark inputs (#1b1b1b) sit crisply against #2d2d2d panels.
	var field := StyleBoxFlat.new()
	field.bg_color = Color("1b1b1b")
	field.border_color = Color("444444")
	field.set_border_width_all(1)
	field.set_corner_radius_all(2)
	field.content_margin_left = 7; field.content_margin_right = 7
	field.content_margin_top = 4; field.content_margin_bottom = 4
	var field_focus := field.duplicate()
	field_focus.border_color = Color("2b8bc4")
	for type in ["LineEdit", "SpinBox"]:
		skin.set_stylebox("normal", type, field)
		skin.set_stylebox("read_only", type, btn_disabled)
		skin.set_stylebox("focus", type, field_focus)
		skin.set_color("font_color", type, Color("f2f2f2"))
		skin.set_color("font_placeholder_color", type, Color("787878"))

	skin.set_color("font_color", "Label", Color("e0e0e0"))
	for type in ["HBoxContainer", "VBoxContainer", "GridContainer", "HFlowContainer", "VFlowContainer"]:
		for constant in ["separation", "h_separation", "v_separation"]:
			skin.set_constant(constant, type, 5)

	_style_scrollbars(skin)
	_style_panels_and_lists(skin)
	_style_graph(skin)
	return skin

static func _style_scrollbars(skin: Theme) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("1f1f1f")
	track.content_margin_left = 2; track.content_margin_right = 2
	track.content_margin_top = 2; track.content_margin_bottom = 2
	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color("4f4f4f")
	grabber.set_corner_radius_all(2)
	var grabber_hi := grabber.duplicate(); grabber_hi.bg_color = Color("666666")
	var grabber_pr := grabber.duplicate(); grabber_pr.bg_color = Color("2274a5")
	for type in ["VScrollBar", "HScrollBar"]:
		skin.set_stylebox("scroll", type, track)
		skin.set_stylebox("scroll_focus", type, track)
		skin.set_stylebox("grabber", type, grabber)
		skin.set_stylebox("grabber_highlight", type, grabber_hi)
		skin.set_stylebox("grabber_pressed", type, grabber_pr)

static func _style_panels_and_lists(skin: Theme) -> void:
	# Mid-dark charcoal panels (#2c2c2c) so jet-black headers (#151515) pop unmistakably.
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("2c2c2c")
	surface.border_color = Color("1b1b1b")
	surface.set_border_width_all(1)
	surface.set_corner_radius_all(2)
	surface.content_margin_left = 6; surface.content_margin_right = 6
	surface.content_margin_top = 6; surface.content_margin_bottom = 6
	skin.set_stylebox("panel", "PanelContainer", surface)

	var list_panel := StyleBoxFlat.new()
	list_panel.bg_color = Color("232323")
	list_panel.border_color = Color("191919")
	list_panel.set_border_width_all(1)
	list_panel.set_corner_radius_all(2)
	list_panel.content_margin_left = 5; list_panel.content_margin_right = 5
	list_panel.content_margin_top = 4; list_panel.content_margin_bottom = 4

	var selected := StyleBoxFlat.new()
	selected.bg_color = Color("2274a5")
	selected.set_corner_radius_all(2)

	var hovered := StyleBoxFlat.new()
	hovered.bg_color = Color("343434")
	hovered.set_corner_radius_all(2)

	skin.set_stylebox("panel", "Tree", list_panel)
	skin.set_stylebox("selected", "Tree", selected)
	skin.set_stylebox("selected_focus", "Tree", selected)
	skin.set_stylebox("hovered", "Tree", hovered)
	skin.set_color("font_color", "Tree", Color("e0e0e0"))
	skin.set_color("font_selected_color", "Tree", Color("ffffff"))
	skin.set_constant("v_separation", "Tree", 4)

	skin.set_stylebox("panel", "ItemList", list_panel)
	skin.set_stylebox("selected", "ItemList", selected)
	skin.set_stylebox("selected_focus", "ItemList", selected)
	skin.set_stylebox("hovered", "ItemList", hovered)
	skin.set_color("font_color", "ItemList", Color("e0e0e0"))
	skin.set_color("font_selected_color", "ItemList", Color("ffffff"))
	skin.set_constant("v_separation", "ItemList", 5)

	# DxO signature solid-blue active tab (like "PhotoLibrary | Customize").
	var tab_panel := StyleBoxFlat.new()
	tab_panel.bg_color = Color("262626")
	tab_panel.border_color = Color("191919")
	tab_panel.set_border_width_all(1)
	tab_panel.set_corner_radius_all(2)
	tab_panel.content_margin_left = 6; tab_panel.content_margin_right = 6
	tab_panel.content_margin_top = 6; tab_panel.content_margin_bottom = 6

	var tab_active := StyleBoxFlat.new()
	tab_active.bg_color = Color("2274a5")
	tab_active.corner_radius_top_left = 2; tab_active.corner_radius_top_right = 2
	tab_active.content_margin_left = 18; tab_active.content_margin_right = 18
	tab_active.content_margin_top = 6; tab_active.content_margin_bottom = 6

	var tab_inactive := tab_active.duplicate()
	tab_inactive.bg_color = Color("1a1a1a")

	var tab_hover := tab_inactive.duplicate()
	tab_hover.bg_color = Color("2f2f2f")

	for type in ["TabContainer", "TabBar"]:
		skin.set_stylebox("panel", type, tab_panel)
		skin.set_stylebox("tab_selected", type, tab_active)
		skin.set_stylebox("tab_unselected", type, tab_inactive)
		skin.set_stylebox("tab_hovered", type, tab_hover)
		skin.set_color("font_selected_color", type, Color("ffffff"))
		skin.set_color("font_unselected_color", type, Color("a4a4a4"))
		skin.set_color("font_hovered_color", type, Color("ededed"))

	var popup := StyleBoxFlat.new()
	popup.bg_color = Color("2d2d2d")
	popup.border_color = Color("4c4c4c")
	popup.set_border_width_all(1)
	popup.set_corner_radius_all(2)
	popup.content_margin_left = 4; popup.content_margin_right = 4
	popup.content_margin_top = 4; popup.content_margin_bottom = 4
	skin.set_stylebox("panel", "PopupMenu", popup)
	skin.set_stylebox("hover", "PopupMenu", selected)
	skin.set_color("font_color", "PopupMenu", Color("ededed"))
	skin.set_color("font_hover_color", "PopupMenu", Color("ffffff"))

	var vsep := StyleBoxLine.new()
	vsep.color = Color("4a4a4a"); vsep.thickness = 1; vsep.vertical = true
	skin.set_stylebox("separator", "VSeparator", vsep)
	skin.set_constant("separation", "VSeparator", 10)
	var hsep := StyleBoxLine.new()
	hsep.color = Color("3c3c3c"); hsep.thickness = 1
	skin.set_stylebox("separator", "HSeparator", hsep)
	skin.set_constant("separation", "HSeparator", 6)
	skin.set_constant("separation", "HSplitContainer", 6)
	skin.set_constant("separation", "VSplitContainer", 6)

static func _style_graph(skin: Theme) -> void:
	var canvas := StyleBoxFlat.new()
	canvas.bg_color = Color("181818")
	skin.set_stylebox("panel", "GraphEdit", canvas)
	skin.set_color("grid_major", "GraphEdit", Color(1.0, 1.0, 1.0, 0.065))
	skin.set_color("grid_minor", "GraphEdit", Color(1.0, 1.0, 1.0, 0.02))
	skin.set_color("selection_fill", "GraphEdit", Color(0.13, 0.45, 0.65, 0.22))
	skin.set_color("selection_stroke", "GraphEdit", Color("2b8bc4"))
	skin.set_color("connection_hover_tint_color", "GraphEdit", Color("4ea3ff"))
	skin.set_color("connection_rim_color", "GraphEdit", Color("0f0f0f"))

	var node_body := StyleBoxFlat.new()
	node_body.bg_color = Color("2b2b2b")
	node_body.border_color = Color("464646")
	node_body.border_width_left = 1
	node_body.border_width_right = 1
	node_body.border_width_bottom = 1
	node_body.border_width_top = 0
	node_body.corner_radius_bottom_left = 3
	node_body.corner_radius_bottom_right = 3
	node_body.content_margin_left = 14
	node_body.content_margin_right = 14
	node_body.content_margin_top = 8
	node_body.content_margin_bottom = 10
	node_body.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	node_body.shadow_size = 7
	node_body.shadow_offset = Vector2(0, 3)

	var node_body_sel := node_body.duplicate()
	node_body_sel.bg_color = Color("303030")
	node_body_sel.border_color = Color("2b8bc4")
	node_body_sel.border_width_left = 2
	node_body_sel.border_width_right = 2
	node_body_sel.border_width_bottom = 2
	node_body_sel.shadow_color = Color(0.0, 0.0, 0.0, 0.65)

	var node_title := StyleBoxFlat.new()
	node_title.bg_color = Color("181818")
	node_title.border_color = Color("464646")
	node_title.border_width_left = 1
	node_title.border_width_right = 1
	node_title.border_width_top = 3
	node_title.border_width_bottom = 1
	node_title.corner_radius_top_left = 3
	node_title.corner_radius_top_right = 3
	node_title.content_margin_left = 14
	node_title.content_margin_right = 14
	node_title.content_margin_top = 6
	node_title.content_margin_bottom = 6

	var node_title_sel := node_title.duplicate()
	node_title_sel.bg_color = Color("1e2c38")
	node_title_sel.border_color = Color("2b8bc4")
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
	frame_body.bg_color = Color(0.22, 0.22, 0.22, 0.35)
	frame_body.border_color = Color("4e4e4e")
	frame_body.set_border_width_all(1)
	frame_body.set_corner_radius_all(3)
	frame_body.content_margin_left = 10; frame_body.content_margin_right = 10
	frame_body.content_margin_top = 8; frame_body.content_margin_bottom = 10
	var frame_body_sel := frame_body.duplicate()
	frame_body_sel.border_color = Color("2b8bc4")
	frame_body_sel.set_border_width_all(2)
	var frame_title := StyleBoxFlat.new()
	frame_title.bg_color = Color(0.10, 0.10, 0.10, 0.90)
	frame_title.corner_radius_top_left = 3; frame_title.corner_radius_top_right = 3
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
