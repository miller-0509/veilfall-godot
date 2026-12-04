class_name Art
extends Node2D

## Procedural dark fantasy sprites. Everything is drawn with CanvasItem calls,
## so the project has no texture files to maintain.

var kind := ""
var size := Vector2.ZERO
var accent := Palette.GOLD
var animated := false
var time := 0.0
var slashing := false
var slash_t := 0.0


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
	_glow(Vector2(0, -4), 30.0, Palette.GOLD, 0.42)

	# Tattered dark pilgrim cloak
	var cloak := PackedVector2Array([
		Vector2(-8, -14), Vector2(8, -14),
		Vector2(12, 16), Vector2(7, 24), Vector2(2, 20),
		Vector2(-4, 25), Vector2(-11, 22), Vector2(-13, 12),
	])
	draw_colored_polygon(cloak, Color(0.08, 0.05, 0.09, 0.98))
	var outline := cloak.duplicate()
	outline.append(cloak[0])
	draw_polyline(outline, Color(Palette.GOLD, 0.65), 1.3)

	# Crimson scarf / sash
	draw_rect(Rect2(-9, -13, 18, 5), Palette.BLOOD_BRIGHT)
	draw_line(Vector2(-8, -10), Vector2(-14, 2), Palette.BLOOD, 2.5)

	# Pointed iron hood & helm
	var hood := PackedVector2Array([
		Vector2(-9, -13), Vector2(-7, -25), Vector2(2, -29),
		Vector2(9, -23), Vector2(8, -13),
	])
	draw_colored_polygon(hood, Color(0.12, 0.09, 0.14))
	draw_polyline(hood, Color(Palette.GOLD_BRIGHT, 0.8), 1.3)

	# Visor shadow & glowing ember eye
	draw_rect(Rect2(-3, -20, 10, 5), Palette.SHADOW)
	draw_circle(Vector2(4, -18), 1.8, Palette.GOLD_BRIGHT)

	# Belt clasp & greaves
	draw_rect(Rect2(-2, 2, 5, 4), Palette.GOLD)
	draw_line(Vector2(-5, 22), Vector2(-5, 28), Palette.STONE_EDGE, 2.5)
	draw_line(Vector2(5, 22), Vector2(5, 28), Palette.STONE_EDGE, 2.5)

	if slashing:
		_draw_sword_slash()


func _draw_sword_slash() -> void:
	var alpha := 1.0 - slash_t * 0.35
	var swing := lerpf(-1.15, 0.72, slash_t)
	var hand := Vector2(6.0, -3.0)
	var dir := Vector2(cos(swing), sin(swing))
	var tip := hand + dir * 40.0
	var guard_dir := Vector2(-dir.y, dir.x)

	# Sweeping crimson & gold slash arcs
	var arc_start := swing - 1.35
	draw_arc(hand, 40.0, arc_start, swing, 18, Color(Palette.BLOOD_BRIGHT, 0.78 * alpha), 4.8)
	draw_arc(hand, 35.0, arc_start + 0.18, swing, 18, Color(Palette.GOLD_BRIGHT, 0.92 * alpha), 2.4)
	draw_arc(hand, 28.0, arc_start + 0.32, swing, 14, Color(Palette.BONE, 0.6 * alpha), 1.5)

	# Dark fantasy broadsword
	draw_line(hand - dir * 5.0, hand + dir * 5.0, Palette.IRON, 2.5)
	draw_line(hand + dir * 5.0 - guard_dir * 5.5, hand + dir * 5.0 + guard_dir * 5.5, Palette.GOLD, 2.4)
	draw_line(hand + dir * 5.0, tip, Palette.BONE, 3.0)
	draw_line(hand + dir * 6.0, tip - dir * 2.0, Color(Palette.GOLD_BRIGHT, 0.8), 1.2)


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
	# Soul relic / ember shard
	var pulse := 0.5 + 0.5 * sin(time * 3.0)
	var bob := sin(time * 2.4) * 2.0
	var c := Vector2(0.0, bob)
	_glow(c, 22.0 + 4.0 * pulse, Palette.EMBER, 0.95)
	var diamond := PackedVector2Array([
		c + Vector2(0.0, -10.5),
		c + Vector2(7.5, 0.0),
		c + Vector2(0.0, 10.5),
		c + Vector2(-7.5, 0.0),
	])
	draw_colored_polygon(diamond, Palette.GOLD_BRIGHT)
	draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), Palette.EMBER, 1.4)
	draw_circle(c, 3.0, Palette.BONE)


func _portal() -> void:
	# Ancient Gothic archway & runic gate
	var pulse := 0.5 + 0.5 * sin(time * 2.0)
	_glow(Vector2.ZERO, 72.0, Palette.BLOOD_BRIGHT, 0.65)
	_glow(Vector2.ZERO, 44.0, Palette.GOLD, 0.55)

	# Stone arch frame
	var arch := PackedVector2Array([
		Vector2(-36, 44), Vector2(-36, -12), Vector2(-24, -36),
		Vector2(0, -52), Vector2(24, -36), Vector2(36, -12), Vector2(36, 44),
	])
	draw_polyline(arch, Palette.STONE_EDGE, 6.0)
	draw_polyline(arch, Color(Palette.GOLD, 0.7), 1.5)

	# Runic rings inside the gate
	for radius in [28.0, 20.0, 12.0]:
		draw_arc(Vector2.ZERO, radius + pulse * 1.8, 0.0, TAU, 48, Color(Palette.GOLD, 0.8), 1.6)
	draw_circle(Vector2.ZERO, 10.0, Palette.VOID)
	var sigil := PackedVector2Array([
		Vector2(0, -7), Vector2(5, 0), Vector2(0, 7), Vector2(-5, 0),
	])
	draw_colored_polygon(sigil, Palette.GOLD_BRIGHT)


func _deck() -> void:
	var rect := Rect2(-size.x * 0.5, -size.y * 0.5, size.x, size.y)
	draw_rect(rect, Palette.STONE_DARK)
	# Carved stone top cap
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, minf(8.0, rect.size.y * 0.35)), Palette.STONE)
	draw_rect(rect, Palette.STONE_EDGE, false, 1.5)
	# Vertical masonry seams
	var seam_x := rect.position.x + 48.0
	while seam_x < rect.end.x - 16.0:
		draw_line(Vector2(seam_x, rect.position.y + 4.0), Vector2(seam_x, rect.end.y - 2.0), Color(Palette.SHADOW, 0.6), 1.0)
		seam_x += 48.0
	# Dark fantasy metallic/blood trim along top
	draw_line(Vector2(rect.position.x + 4.0, rect.position.y + 1.5), Vector2(rect.end.x - 4.0, rect.position.y + 1.5), Color(accent, 0.85), 1.6)
	draw_rect(Rect2(rect.position.x, rect.end.y, rect.size.x, 6.0), Color(Palette.SHADOW, 0.55))


func _spike() -> void:
	var count := maxi(1, roundi(size.x / 22.0))
	var width := size.x / count
	for i in count:
		var left := -size.x * 0.5 + i * width
		var tip := Vector2(left + width * 0.5, -22.0)
		var points := PackedVector2Array([
			Vector2(left, 0.0),
			Vector2(left + width, 0.0),
			tip,
		])
		draw_colored_polygon(points, Palette.IRON)
		# Blood-stained upper tip
		var blood_tip := PackedVector2Array([
			Vector2(left + width * 0.28, -9.5),
			Vector2(left + width * 0.72, -9.5),
			tip,
		])
		draw_colored_polygon(blood_tip, Color(Palette.BLOOD, 0.9))
		draw_polyline(PackedVector2Array([points[0], tip, points[1]]), Palette.BLOOD_BRIGHT, 1.3)
