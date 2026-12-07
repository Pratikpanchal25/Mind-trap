class_name MindTrapTheme
extends RefCounted
## Factory for Mind Trap's rounded, 3D-beveled, warm cartoon UI styles and theme.

const FONT_BOLD_PATH := "res://assets/fonts/Ubuntu-B.ttf"
const FONT_REG_PATH := "res://assets/fonts/Ubuntu-R.ttf"

const COL_GOLD_TOP := Color(1.0, 0.84, 0.18)
const COL_GOLD_BOT := Color(0.92, 0.62, 0.08)
const COL_GOLD_BORDER := Color(0.38, 0.19, 0.06)
const COL_TEXT_DARK := Color(0.28, 0.15, 0.08)
const COL_TEXT_PLUM := Color(0.26, 0.18, 0.24)

const COL_CREAM := Color(0.99, 0.96, 0.92)
const COL_CREAM_BORDER := Color(0.76, 0.67, 0.60)

const COL_WOOD := Color(0.74, 0.45, 0.24)
const COL_WOOD_DARK := Color(0.42, 0.22, 0.11)
const COL_COCOA_HUD := Color(0.38, 0.23, 0.15)
const COL_COCOA_BORDER := Color(0.20, 0.11, 0.06)

const COL_PLUM_HUD := Color(0.25, 0.18, 0.31, 0.94)
const COL_PLUM_BORDER := Color(0.14, 0.09, 0.19)

const COL_GREEN := Color(0.25, 0.80, 0.30)
const COL_GREEN_BORDER := Color(0.11, 0.46, 0.15)

const COL_PURPLE_TOP := Color(0.56, 0.28, 0.78)
const COL_PURPLE_BORDER := Color(0.25, 0.10, 0.38)

const COL_BLUE_TOP := Color(0.26, 0.56, 0.94)
const COL_BLUE_BORDER := Color(0.10, 0.28, 0.56)


static func get_bold_font() -> Font:
	return load(FONT_BOLD_PATH)


static func get_regular_font() -> Font:
	return load(FONT_REG_PATH)


static func make_pill_style(
	bg: Color,
	border: Color,
	radius: int = 44,
	border_w: int = 4,
	bottom_lip: int = 7,
	shadow_alpha: float = 0.20
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_right = border_w
	sb.border_width_top = border_w
	sb.border_width_bottom = border_w + bottom_lip
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.shadow_color = Color(0.10, 0.05, 0.08, shadow_alpha)
	sb.shadow_size = 7
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14 + bottom_lip
	return sb


static func apply_gold_button(btn: Button, radius: int = 48) -> void:
	var normal := make_pill_style(COL_GOLD_TOP, COL_GOLD_BORDER, radius, 4, 8)
	var hover := make_pill_style(Color(1.0, 0.89, 0.30), COL_GOLD_BORDER, radius, 4, 8)
	var pressed := make_pill_style(COL_GOLD_BOT, COL_GOLD_BORDER, radius, 4, 3)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", COL_TEXT_DARK)
	btn.add_theme_color_override("font_hover_color", COL_TEXT_DARK)
	btn.add_theme_color_override("font_pressed_color", COL_TEXT_DARK)
	btn.add_theme_font_override("font", get_bold_font())


static func apply_cream_button(btn: Button, radius: int = 38) -> void:
	var normal := make_pill_style(COL_CREAM, COL_CREAM_BORDER, radius, 3, 6)
	var hover := make_pill_style(Color(1.0, 0.99, 0.97), COL_CREAM_BORDER, radius, 3, 6)
	var pressed := make_pill_style(Color(0.92, 0.87, 0.82), COL_CREAM_BORDER, radius, 3, 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", COL_TEXT_PLUM)
	btn.add_theme_color_override("font_hover_color", COL_TEXT_PLUM)
	btn.add_theme_color_override("font_pressed_color", COL_TEXT_PLUM)
	btn.add_theme_font_override("font", get_bold_font())


static func apply_wood_circle_button(btn: Button, radius: int = 44) -> void:
	var normal := make_pill_style(COL_WOOD, COL_WOOD_DARK, radius, 4, 6)
	var hover := make_pill_style(Color(0.82, 0.52, 0.30), COL_WOOD_DARK, radius, 4, 6)
	var pressed := make_pill_style(Color(0.62, 0.36, 0.18), COL_WOOD_DARK, radius, 4, 2)
	for sb in [normal, hover, pressed]:
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_font_override("font", get_bold_font())


static func apply_plum_circle_button(btn: Button, radius: int = 40) -> void:
	var normal := make_pill_style(COL_PLUM_HUD, COL_PLUM_BORDER, radius, 3, 4)
	var hover := make_pill_style(Color(0.33, 0.24, 0.40, 0.96), COL_PLUM_BORDER, radius, 3, 4)
	var pressed := make_pill_style(Color(0.19, 0.13, 0.25, 0.98), COL_PLUM_BORDER, radius, 3, 2)
	for sb in [normal, hover, pressed]:
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


static func apply_cocoa_circle_button(btn: Button, radius: int = 44) -> void:
	var normal := make_pill_style(COL_COCOA_HUD, COL_COCOA_BORDER, radius, 3, 4, 0.26)
	var hover := make_pill_style(Color(0.46, 0.29, 0.19), COL_COCOA_BORDER, radius, 3, 4, 0.26)
	var pressed := make_pill_style(Color(0.30, 0.18, 0.11), COL_COCOA_BORDER, radius, 3, 2, 0.20)
	for sb in [normal, hover, pressed]:
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_font_override("font", get_bold_font())


static func make_play_mat_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.985, 0.96, 0.905, 0.99)
	sb.border_color = Color(0.81, 0.74, 0.65, 1.0)
	sb.set_border_width_all(3)
	sb.border_width_bottom = 6
	sb.set_corner_radius_all(42)
	sb.shadow_color = Color(0.18, 0.11, 0.06, 0.14)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 5)
	return sb


static func make_card_panel_style(bg: Color = Color(0.99, 0.96, 0.91), border: Color = Color(0.55, 0.34, 0.20), radius: int = 38) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(4)
	sb.border_width_bottom = 10
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.08, 0.04, 0.10, 0.26)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0, 8)
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 32
	sb.content_margin_bottom = 36
	return sb


static func apply_purple_button(btn: Button, radius: int = 38) -> void:
	var normal := make_pill_style(COL_PURPLE_TOP, COL_PURPLE_BORDER, radius, 4, 7)
	var hover := make_pill_style(Color(0.64, 0.36, 0.86), COL_PURPLE_BORDER, radius, 4, 7)
	var pressed := make_pill_style(Color(0.42, 0.18, 0.62), COL_PURPLE_BORDER, radius, 4, 3)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_font_override("font", get_bold_font())


static func apply_blue_button(btn: Button, radius: int = 38) -> void:
	var normal := make_pill_style(COL_BLUE_TOP, COL_BLUE_BORDER, radius, 4, 7)
	var hover := make_pill_style(Color(0.36, 0.66, 0.98), COL_BLUE_BORDER, radius, 4, 7)
	var pressed := make_pill_style(Color(0.18, 0.42, 0.78), COL_BLUE_BORDER, radius, 4, 3)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_font_override("font", get_bold_font())


static func make_parchment_style() -> StyleBoxFlat:
	var sb := make_card_panel_style(Color(0.995, 0.988, 0.965), Color(0.82, 0.75, 0.66), 36)
	sb.set_border_width_all(3)
	sb.border_width_bottom = 6
	sb.shadow_color = Color(0.18, 0.11, 0.06, 0.14)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 36
	sb.content_margin_right = 36
	sb.content_margin_top = 34
	sb.content_margin_bottom = 36
	return sb


static func apply_mobile_safe_area(safe_ctrl: Control, host: Control, max_width: float = 1024.0, min_top: float = 72.0, min_bottom: float = 48.0) -> void:
	if safe_ctrl == null or host == null:
		return
	var host_sz := host.size
	if host_sz.x < 100.0 or host_sz.y < 100.0:
		host_sz = host.get_viewport_rect().size
	if host_sz.x < 100.0:
		host_sz = Vector2(1080.0, 2400.0)

	var top_pad := min_top
	var bot_pad := min_bottom
	var side_pad := 28.0
	var win_sz := DisplayServer.window_get_size()
	if win_sz.x > 0 and win_sz.y > 0:
		var safe := DisplayServer.get_display_safe_area()
		if safe.size.x > 0 and safe.size.y > 0:
			var sc_x := host_sz.x / float(win_sz.x)
			var sc_y := host_sz.y / float(win_sz.y)
			var os_top := float(safe.position.y) * sc_y
			var os_bot := float(win_sz.y - (safe.position.y + safe.size.y)) * sc_y
			var os_left := float(safe.position.x) * sc_x
			var os_right := float(win_sz.x - (safe.position.x + safe.size.x)) * sc_x
			top_pad = maxf(min_top, os_top + 18.0)
			bot_pad = maxf(min_bottom, os_bot + 16.0)
			side_pad = maxf(side_pad, maxf(os_left, os_right) + 16.0)

	var content_w := minf(max_width, maxf(320.0, host_sz.x - side_pad * 2.0))
	safe_ctrl.anchor_left = 0.5
	safe_ctrl.anchor_right = 0.5
	safe_ctrl.anchor_top = 0.0
	safe_ctrl.anchor_bottom = 1.0
	safe_ctrl.offset_left = -content_w * 0.5
	safe_ctrl.offset_right = content_w * 0.5
	safe_ctrl.offset_top = top_pad
	safe_ctrl.offset_bottom = -bot_pad
