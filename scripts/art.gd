class_name Art
extends Node2D

## Procedural sprites. Everything is drawn with CanvasItem calls, so the
## project has no texture files to maintain.

var kind := ""
var size := Vector2.ZERO
var accent := Palette.CYAN
var animated := false
var time := 0.0


func _process(delta: float) -> void:
	if animated:
		time += delta
		queue_redraw()


func _draw() -> void:
	match kind:
		"player":
			_player()
		"wraith":
			_wraith()
		"orb":
			_orb()
		"portal":
			_portal()
		"deck":
			_deck()
		"spike":
			_spike()


func _glow(center: Vector2, radius: float, color: Color, strength: float) -> void:
	for i in 6:
		var t := float(i) / 5.0
		draw_circle(center, radius * (1.0 - t * 0.75), Color(color, strength * (0.05 + 0.09 * t)))


func _player() -> void:
	_glow(Vector2.ZERO, 30.0, Palette.CYAN, 0.6)
	draw_rect(Rect2(-13, -26, 26, 52), Color(0.02, 0.02, 0.06, 0.95))
	draw_rect(Rect2(-13, -26, 26, 52), Palette.CYAN, false, 2.0)
	draw_rect(Rect2(-8, -19, 16, 5), Palette.MAGENTA)
	draw_circle(Vector2(3, -3), 2.4, Color.WHITE)
	draw_line(Vector2(-6, 26), Vector2(-6, 31), Palette.CYAN, 2.0)
	draw_line(Vector2(6, 26), Vector2(6, 31), Palette.CYAN, 2.0)


func _wraith() -> void:
	var pulse := 0.5 + 0.5 * sin(time * 2.0)
	_glow(Vector2(0, 4), 46.0, Palette.BLOOD_BRIGHT, 0.7 + 0.3 * pulse)

	var cloak := PackedVector2Array([
		Vector2(0, -38), Vector2(14, -30), Vector2(20, -4), Vector2(24, 30), Vector2(26, 42),
		Vector2(18, 36), Vector2(14, 42), Vector2(8, 36), Vector2(3, 40), Vector2(0, 34),
		Vector2(-3, 40), Vector2(-8, 36), Vector2(-14, 42), Vector2(-18, 36), Vector2(-26, 42),
		Vector2(-24, 30), Vector2(-20, -4), Vector2(-14, -30),
	])
	draw_colored_polygon(cloak, Color(0.09, 0.02, 0.05))
	var outline := cloak.duplicate()
	outline.append(cloak[0])
	draw_polyline(outline, Color(Palette.BLOOD_BRIGHT, 0.75), 1.4)

	draw_circle(Vector2(0, -8), 13.0, Color(0.02, 0.01, 0.02))
	draw_circle(Vector2(0, -9), 8.5, Palette.BONE)
	draw_circle(Vector2(-3.5, -10), 1.8, Color(1.0, 0.35, 0.24))
	draw_circle(Vector2(3.5, -10), 1.8, Color(1.0, 0.35, 0.24))
	draw_line(Vector2(-6, -18), Vector2(-15, -30), Color(Palette.BONE, 0.85), 1.6)
	draw_line(Vector2(6, -18), Vector2(15, -30), Color(Palette.BONE, 0.85), 1.6)
	draw_rect(Rect2(-3, 9, 6, 6), Palette.GOLD)
	draw_circle(Vector2(0, 12), 2.0, Palette.BLOOD_BRIGHT)


func _orb() -> void:
	var pulse := 0.5 + 0.5 * sin(time * 3.0)
	_glow(Vector2.ZERO, 22.0 + 4.0 * pulse, Palette.CYAN, 1.0)
	draw_circle(Vector2.ZERO, 8.0, Palette.CYAN)
	draw_circle(Vector2.ZERO, 3.5, Color.WHITE)


func _portal() -> void:
	var pulse := 0.5 + 0.5 * sin(time * 2.0)
	_glow(Vector2.ZERO, 70.0, Palette.MAGENTA, 0.8)
	for radius in [36.0, 26.0, 16.0]:
		draw_arc(Vector2.ZERO, radius + pulse * 2.0, 0.0, TAU, 48, Palette.MAGENTA, 2.0)
	draw_circle(Vector2.ZERO, 10.0, Color(0.02, 0.0, 0.05))
	draw_circle(Vector2.ZERO, 5.0, Palette.CYAN)


func _deck() -> void:
	var rect := Rect2(-size.x * 0.5, -size.y * 0.5, size.x, size.y)
	draw_rect(rect, Color(0.03, 0.02, 0.07, 0.96))
	draw_rect(rect, Color(accent, 0.85), false, 2.0)
	draw_line(Vector2(rect.position.x + 8.0, rect.position.y + 3.0), Vector2(rect.end.x - 8.0, rect.position.y + 3.0), Color(accent, 0.7), 1.0)
	draw_rect(Rect2(rect.position.x, rect.end.y, rect.size.x, 6.0), Color(accent, 0.12))


func _spike() -> void:
	var count := maxi(1, roundi(size.x / 22.0))
	var width := size.x / count
	for i in count:
		var left := -size.x * 0.5 + i * width
		var points := PackedVector2Array([
			Vector2(left, 0.0),
			Vector2(left + width, 0.0),
			Vector2(left + width * 0.5, -22.0),
		])
		draw_colored_polygon(points, Color(Palette.RED, 0.85))
		draw_polyline(PackedVector2Array([points[0], points[2], points[1]]), Palette.RED.lightened(0.2), 1.5)
