class_name Hud
extends CanvasLayer

## All interface screens: HUD, title menu, pause and results. Designed on a
## 960x540 canvas and scaled by the window (canvas_items stretch).

signal action_requested(action: String)

var font_display: Font
var font_serif: Font
var root: Control
var hud_root: Control
var menu_root: Control
var pause_root: Control
var results_root: Control
var fade_rect: ColorRect
var flash_rect: ColorRect
var score_label: Label
var shard_label: Label
var time_label: Label
var dash_fill: ColorRect
var start_button: Button
var result_title: Label
var result_reason: Label
var result_values: Array[Label] = []
var result_status: Label
var result_prompt: Label
var segments: Array[ColorRect] = []
var blink_tween: Tween
var flash_tween: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS

	font_display = _load_font("res://fonts/Cinzel.ttf", PackedStringArray(["Cinzel", "Georgia", "serif"]))
	font_serif = _load_font("res://fonts/EBGaramond.ttf", PackedStringArray(["EB Garamond", "Georgia", "serif"]))

	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme := Theme.new()
	theme.default_font = font_serif
	theme.default_font_size = 14
	root.theme = theme
	add_child(root)

	hud_root = _full(root)
	menu_root = _full(root)
	pause_root = _full(root)
	results_root = _full(root)

	_build_hud()
	_build_menu()
	_build_pause()
	_build_results()

	flash_rect = _overlay(root, Color(Palette.BLOOD, 0.0))
	fade_rect = _overlay(root, Color(Palette.UI_VOID, 1.0))

	show_menu()
	fade_in(0.9)


func show_menu() -> void:
	hud_root.visible = false
	menu_root.visible = true
	pause_root.visible = false
	results_root.visible = false
	_blink(start_button)
	start_button.call_deferred("grab_focus")


func show_play() -> void:
	hud_root.visible = true
	menu_root.visible = false
	pause_root.visible = false
	results_root.visible = false


func show_pause(on: bool) -> void:
	pause_root.visible = on


func show_results(won: bool, reason: String, score: int, collected: int, total: int, elapsed: float) -> void:
	hud_root.visible = false
	menu_root.visible = false
	pause_root.visible = false
	results_root.visible = true

	var accent := Palette.GOLD if won else Palette.BLOOD_BRIGHT
	result_title.text = "VICTORIA" if won else "HAS CAÍDO"
	result_title.add_theme_color_override("font_shadow_color", Color(accent, 0.6))
	result_reason.text = reason
	result_reason.add_theme_color_override("font_color", accent)
	result_reason.add_theme_color_override("font_shadow_color", Color(accent, 0.5))

	result_values[0].text = "%04d" % score
	result_values[1].text = "%d/%d" % [collected, total]
	result_values[2].text = _format_time(elapsed)
	result_values[3].text = _rank(won, collected, total)
	result_values[3].add_theme_color_override("font_color", accent)

	result_status.text = "EL REINO RECUERDA TU NOMBRE" if won else "LA OSCURIDAD RECLAMA SU TRIBUTO"
	result_prompt.text = "R / ENTER PARA CAMINAR DE NUEVO" if won else "R / ENTER PARA ALZARTE DE NUEVO"

	var count := clampi(total, 1, segments.size())
	var slot := 392.0 / count
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < count
		if not segment.visible:
			continue
		segment.position = Vector2(284.0 + i * slot, 369.0)
		segment.size = Vector2(maxf(slot - 6.0, 6.0), 3.0)
		segment.color = Color(accent, 0.9) if i < collected else Color(Palette.BONE, 0.1)

	_blink(result_prompt)


func update_stats(score: int, collected: int, total: int, elapsed: float, dash_ratio: float) -> void:
	score_label.text = "%04d" % score
	shard_label.text = "%02d/%02d" % [collected, total]
	time_label.text = _format_time(elapsed)
	dash_fill.size.x = maxf(1.0, 140.0 * dash_ratio)
	dash_fill.color = Palette.GOLD if dash_ratio >= 1.0 else Palette.BLOOD_BRIGHT


func flash(color: Color, peak: float, duration: float) -> void:
	if flash_tween:
		flash_tween.kill()
	flash_rect.color = Color(color, peak)
	flash_tween = create_tween()
	flash_tween.tween_property(flash_rect, "color:a", 0.0, duration)


func fade_in(duration: float) -> void:
	fade_rect.color = Color(Palette.UI_VOID, 1.0)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, duration)


func _build_hud() -> void:
	var band := _rect(hud_root, Vector2.ZERO, Vector2(960, 76), Color(Palette.INK, 0.68))
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect(hud_root, Vector2(22, 74), Vector2(916, 1), Color(Palette.GOLD, 0.32))
	_rect(hud_root, Vector2(172, 0), Vector2(1, 74), Color(Palette.GOLD, 0.12))
	_rect(hud_root, Vector2(774, 0), Vector2(1, 74), Color(Palette.GOLD, 0.12))

	_text(hud_root, "PUNTOS", 26, 140, 26, 10, Palette.GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	score_label = _text(hud_root, "0000", 26, 150, 58, 30, Palette.BONE, HORIZONTAL_ALIGNMENT_LEFT, true, Palette.GOLD)

	_text(hud_root, "FRAGMENTOS", 190, 200, 26, 10, Palette.BLOOD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT)
	shard_label = _text(hud_root, "00/14", 190, 180, 52, 20, Palette.BLOOD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, true, Palette.BLOOD)

	_text(hud_root, "ESTANCIA I // UMBRAL DE CENIZA", 0, 960, 26, 11, Color(Palette.BONE_DIM, 0.8), HORIZONTAL_ALIGNMENT_CENTER)
	time_label = _text(hud_root, "00:00", 0, 960, 50, 14, Palette.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, Palette.GOLD)

	_text(hud_root, "IMPULSO", 734, 200, 26, 10, Palette.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_rect(hud_root, Vector2(792, 37), Vector2(144, 11), Color(Palette.GOLD, 0.42))
	_rect(hud_root, Vector2(793, 38), Vector2(142, 9), Color(Palette.SHADOW, 0.85))
	dash_fill = _rect(hud_root, Vector2(794, 39.5), Vector2(140, 5), Palette.GOLD)

	_text(hud_root, "ESC  PAUSA", 734, 200, 62, 9, Color(Palette.BONE_DIM, 0.6), HORIZONTAL_ALIGNMENT_RIGHT)
	_text(hud_root, "← → / A D  MOVER     ESPACIO  SALTAR     SHIFT  IMPULSO     M  SONIDO", 20, 920, 524, 9, Color(Palette.BONE_DIM, 0.5), HORIZONTAL_ALIGNMENT_LEFT)


func _build_menu() -> void:
	_overlay(menu_root, Color(Palette.UI_VOID, 0.52))
	var frame := Ornament.new()
	frame.kind = "frame"
	frame.color = Palette.GOLD
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.add_child(frame)

	_text(menu_root, "EL VELO SE DESGARRA", 0, 960, 68, 10, Palette.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, Color(Palette.GOLD, 0.6))
	_text(menu_root, "VEILFALL", 0, 960, 126, 74, Color(Palette.BLOOD, 0.3), HORIZONTAL_ALIGNMENT_CENTER, true, Palette.BLOOD)
	var title := _text(menu_root, "VEILFALL", 0, 960, 122, 66, Palette.BONE, HORIZONTAL_ALIGNMENT_CENTER, true, Palette.GOLD_BRIGHT)
	title.add_theme_color_override("font_outline_color", Palette.SHADOW)
	title.add_theme_constant_override("outline_size", 2)
	_text(menu_root, "PLATAFORMAS DE FANTASÍA OSCURA", 0, 960, 196, 12, Palette.BLOOD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, Palette.BLOOD)

	var rule := Ornament.new()
	rule.color = Palette.GOLD
	rule.position = Vector2(260, 218)
	rule.size = Vector2(440, 12)
	menu_root.add_child(rule)

	start_button = Button.new()
	start_button.text = "PULSA ENTER PARA DESCENDER"
	start_button.position = Vector2(225, 290)
	start_button.size = Vector2(510, 76)
	start_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_button.add_theme_font_override("font", font_display)
	start_button.add_theme_font_size_override("font_size", 17)
	start_button.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	start_button.add_theme_color_override("font_hover_color", Palette.BONE)
	start_button.add_theme_color_override("font_focus_color", Palette.BONE)
	start_button.add_theme_color_override("font_pressed_color", Palette.BONE)
	start_button.add_theme_stylebox_override("normal", _panel_style(Color(Palette.INK, 0.74), Palette.GOLD, 0.9))
	start_button.add_theme_stylebox_override("hover", _panel_style(Color(Palette.INK, 0.85), Palette.BLOOD_BRIGHT, 1.0))
	start_button.add_theme_stylebox_override("focus", _panel_style(Color(Palette.INK, 0.85), Palette.GOLD_BRIGHT, 1.0))
	start_button.add_theme_stylebox_override("pressed", _panel_style(Color(Palette.BLOOD, 0.5), Palette.GOLD_BRIGHT, 1.0))
	start_button.pressed.connect(func() -> void: action_requested.emit("start"))
	menu_root.add_child(start_button)

	_text(menu_root, "← → / A D  MOVER      ESPACIO  SALTAR / DOBLE SALTO      SHIFT  IMPULSO      ESC  PAUSA      M  SONIDO", 0, 960, 512, 11, Color(Palette.BONE_DIM, 0.55), HORIZONTAL_ALIGNMENT_CENTER)


func _build_pause() -> void:
	_overlay(pause_root, Color(Palette.UI_VOID, 0.76))
	var panel := Panel.new()
	panel.position = Vector2(250, 162)
	panel.size = Vector2(460, 216)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _panel_style(Color(Palette.INK, 0.94), Palette.GOLD, 0.8))
	pause_root.add_child(panel)

	_text(pause_root, "EL MUNDO CONTIENE EL ALIENTO", 0, 960, 208, 9, Color(Palette.GOLD, 0.7), HORIZONTAL_ALIGNMENT_CENTER, false, Palette.GOLD)
	_text(pause_root, "PAUSA", 0, 960, 262, 46, Palette.BONE, HORIZONTAL_ALIGNMENT_CENTER, true, Palette.GOLD)
	var rule := Ornament.new()
	rule.color = Palette.GOLD
	rule.position = Vector2(330, 284)
	rule.size = Vector2(300, 12)
	pause_root.add_child(rule)
	_text(pause_root, "ESC / P PARA CONTINUAR", 0, 960, 320, 12, Palette.GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, Palette.GOLD)


func _build_results() -> void:
	_overlay(results_root, Color(Palette.UI_VOID, 0.46))
	var veil := _rect(results_root, Vector2(0, 24), Vector2(960, 220), Color(Palette.UI_VOID, 0.7))
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE

	result_title = _text(results_root, "", 0, 960, 118, 54, Palette.BONE, HORIZONTAL_ALIGNMENT_CENTER, true, Palette.GOLD)
	result_title.add_theme_color_override("font_outline_color", Palette.SHADOW)
	result_title.add_theme_constant_override("outline_size", 2)
	result_reason = _text(results_root, "", 0, 960, 172, 12, Palette.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false, Palette.GOLD)

	var rule := Ornament.new()
	rule.color = Palette.GOLD
	rule.position = Vector2(280, 192)
	rule.size = Vector2(400, 12)
	results_root.add_child(rule)

	var panel := Panel.new()
	panel.position = Vector2(200, 228)
	panel.size = Vector2(560, 178)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _panel_style(Color(Palette.INK, 0.92), Palette.GOLD, 0.8))
	results_root.add_child(panel)

	var captions := ["PUNTOS", "FRAGMENTOS", "TIEMPO", "RANGO"]
	var columns := [272.0, 412.0, 548.0, 688.0]
	for i in captions.size():
		_text(results_root, captions[i], columns[i] - 80.0, 160, 258, 9, Palette.BONE_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		result_values.append(_text(results_root, "", columns[i] - 80.0, 160, 280, 32, Palette.BONE, HORIZONTAL_ALIGNMENT_CENTER, true))

	result_status = _text(results_root, "", 0, 960, 344, 9, Color(Palette.BONE_DIM, 0.75), HORIZONTAL_ALIGNMENT_CENTER)

	for i in 14:
		var segment := _rect(results_root, Vector2.ZERO, Vector2(6, 3), Color(Palette.BONE, 0.1))
		segment.visible = false
		segments.append(segment)

	result_prompt = _text(results_root, "", 0, 960, 448, 16, Palette.GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_CENTER, true, Palette.GOLD)
	_text(results_root, "ESC PARA VOLVER AL UMBRAL", 0, 960, 482, 11, Color(Palette.BONE_DIM, 0.5), HORIZONTAL_ALIGNMENT_CENTER)


func _blink(node: CanvasItem) -> void:
	if blink_tween:
		blink_tween.kill()
	node.modulate = Color.WHITE
	blink_tween = create_tween().set_loops()
	blink_tween.tween_property(node, "modulate:a", 0.45, 0.85).set_trans(Tween.TRANS_SINE)
	blink_tween.tween_property(node, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE)


func _text(parent: Node, text: String, x: float, width: float, center_y: float, size_px: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER, display := false, glow := Color(0, 0, 0, 0)) -> Label:
	var height := size_px * 2.0
	var label := Label.new()
	label.text = text
	label.position = Vector2(x, center_y - height * 0.5)
	label.size = Vector2(width, height)
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", font_display if display else font_serif)
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	if glow.a > 0.0:
		label.add_theme_color_override("font_shadow_color", Color(glow, 0.5))
		label.add_theme_constant_override("shadow_outline_size", int(size_px * 0.12) + 1)
		label.add_theme_constant_override("shadow_offset_x", 0)
		label.add_theme_constant_override("shadow_offset_y", 0)
	parent.add_child(label)
	return label


func _rect(parent: Node, pos: Vector2, size_px: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = pos
	rect.size = size_px
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect


func _overlay(parent: Node, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect


func _full(parent: Node) -> Control:
	var control := Control.new()
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(control)
	return control


func _panel_style(background: Color, border: Color, border_alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(border, border_alpha)
	style.set_border_width_all(1)
	style.shadow_color = Color(0, 0, 0, 0.6)
	style.shadow_size = 12
	return style


func _load_font(path: String, fallback: PackedStringArray) -> Font:
	if ResourceLoader.exists(path):
		return load(path) as Font
	var system := SystemFont.new()
	system.font_names = fallback
	return system


func _rank(won: bool, collected: int, total: int) -> String:
	if total <= 0:
		return "D"
	var ratio := float(collected) / total
	if won and ratio >= 1.0:
		return "S"
	if ratio >= 0.85:
		return "A"
	if ratio >= 0.6:
		return "B"
	if ratio >= 0.35:
		return "C"
	return "D"


@warning_ignore("integer_division")
func _format_time(seconds: float) -> String:
	var total_seconds := int(seconds)
	return "%02d:%02d" % [total_seconds / 60, total_seconds % 60]
