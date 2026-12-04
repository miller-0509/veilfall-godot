class_name Backdrop
extends Node2D

## Parallax gothic ruins and blood moon behind every screen. It lives in a
## CanvasLayer at negative layer, so it is drawn in screen space and scrolls
## with the camera.

const W := 960.0
const H := 540.0
const HORIZON := 330.0
const TILE := 1100.0

var world: World
var stars := PackedVector2Array()
var embers: Array[Vector2] = []
var far_silhouettes: Array[PackedVector2Array] = []
var near_towers: Array[Rect2] = []
var near_spires: Array[PackedVector2Array] = []
var torch_slits: Array[Rect2] = []
var ember_slits: Array[Rect2] = []
var clock := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 80:
		stars.append(Vector2(rng.randf() * W, rng.randf() * (HORIZON - 20.0)))
	for i in 24:
		embers.append(Vector2(rng.randf() * W, rng.randf_range(80.0, H - 20.0)))

	far_silhouettes = _build_crags_and_spires(rng)
	_build_near_ruins(rng)


func _process(delta: float) -> void:
	clock += delta
	queue_redraw()


func _build_crags_and_spires(rng: RandomNumberGenerator) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	var x := 0.0
	while x < TILE:
		var w := rng.randf_range(44.0, 96.0)
		var h := rng.randf_range(85.0, 195.0)
		var top_y := HORIZON - h
		if rng.randf() < 0.55:
			# Gothic cathedral spire silhouette
			var spire_w := w * 0.45
			var cx := x + w * 0.5
			var shoulder_y := top_y + h * 0.35
			result.append(PackedVector2Array([
				Vector2(x, HORIZON),
				Vector2(x, shoulder_y),
				Vector2(cx - spire_w * 0.5, shoulder_y),
				Vector2(cx, top_y),
				Vector2(cx + spire_w * 0.5, shoulder_y),
				Vector2(x + w, shoulder_y),
				Vector2(x + w, HORIZON),
			]))
		else:
			# Jagged mountain / ruined keep
			result.append(PackedVector2Array([
				Vector2(x, HORIZON),
				Vector2(x + w * 0.15, top_y + h * 0.25),
				Vector2(x + w * 0.48, top_y),
				Vector2(x + w * 0.82, top_y + h * 0.2),
				Vector2(x + w, HORIZON),
			]))
		x += w + rng.randf_range(2.0, 14.0)
	return result


func _build_near_ruins(rng: RandomNumberGenerator) -> void:
	var x := 0.0
	while x < TILE:
		var w := rng.randf_range(36.0, 74.0)
		var h := rng.randf_range(70.0, 175.0)
		var rect := Rect2(x, HORIZON - h, w, h)
		near_towers.append(rect)

		if rng.randf() < 0.65:
			# Pointed Gothic roof / spire
			var roof_h := rng.randf_range(22.0, 48.0)
			near_spires.append(PackedVector2Array([
				Vector2(x - 2.0, rect.position.y),
				Vector2(x + w * 0.5, rect.position.y - roof_h),
				Vector2(x + w + 2.0, rect.position.y),
			]))
		else:
			# Battlement merlons
			var merlon_w := 8.0
			var mx := x + 2.0
			while mx + merlon_w <= x + w - 2.0:
				near_towers.append(Rect2(mx, rect.position.y - 8.0, merlon_w, 8.0))
				mx += merlon_w * 2.0

		# Narrow Gothic lancet windows with warm candlelight
		var rows := int(h / 24.0)
		for row in rows:
			for col in 2:
				if rng.randf() < 0.26:
					var win := Rect2(
						x + 9.0 + col * (w * 0.44),
						rect.position.y + 14.0 + row * 24.0,
						3.0,
						9.0
					)
					if rng.randf() < 0.65:
						torch_slits.append(win)
					else:
						ember_slits.append(win)

		x += w + rng.randf_range(8.0, 24.0)


func _draw() -> void:
	var cam := Vector2.ZERO
	if world and is_instance_valid(world.camera):
		cam = world.camera.get_screen_center_position()

	# Nocturnal dark fantasy sky gradient
	for i in 24:
		var t := float(i) / 23.0
		draw_rect(Rect2(0.0, i * 22.5, W, 23.0), Palette.VOID.lerp(Palette.TWILIGHT, t))

	# Dim cold stars
	for star in stars:
		var twinkle := 0.5 + 0.5 * sin(clock * 1.3 + star.x * 0.1)
		draw_circle(star, 1.0, Color(Palette.BONE, 0.14 + 0.28 * twinkle))

	_draw_blood_moon()

	# Far mountain crags & cathedral spires
	_draw_polys(far_silhouettes, cam.x * 0.1, Color(0.06, 0.03, 0.08))

	# Near ruined towers, battlements & spires
	var near_color := Color(0.04, 0.02, 0.06)
	_draw_rects(near_towers, cam.x * 0.24, near_color)
	_draw_polys(near_spires, cam.x * 0.24, near_color)
	_draw_flickering_slits(torch_slits, cam.x * 0.24, Palette.EMBER, 0.72)
	_draw_flickering_slits(ember_slits, cam.x * 0.24, Palette.BLOOD_BRIGHT, 0.65)

	# Abyssal chasm & rolling mist below the horizon
	draw_rect(Rect2(0.0, HORIZON, W, H - HORIZON), Color(0.02, 0.01, 0.03, 0.96))
	_draw_abyss_mist(cam)
	_draw_embers()


func _draw_blood_moon() -> void:
	var center := Vector2(W * 0.76, 138.0 + sin(clock * 0.45) * 4.0)
	var radius := 96.0
	draw_circle(center, radius * 1.45, Color(Palette.BLOOD, 0.08))
	draw_circle(center, radius * 1.18, Color(Palette.BLOOD_BRIGHT, 0.09))
	draw_circle(center, radius, Color(0.55, 0.24, 0.22, 0.88))
	draw_circle(center + Vector2(-10.0, -8.0), radius * 0.86, Color(0.76, 0.56, 0.42, 0.26))
	# Subtle eclipse / shadow crescent
	draw_circle(center + Vector2(-22.0, -14.0), radius * 0.78, Color(0.06, 0.02, 0.06, 0.24))
	draw_arc(center, radius, 0.0, TAU, 64, Color(Palette.GOLD, 0.25), 1.5)


func _draw_polys(polys: Array[PackedVector2Array], offset: float, color: Color) -> void:
	var shift := fposmod(offset, TILE)
	for k in range(-1, 2):
		var dx := k * TILE - shift
		for poly in polys:
			var moved := PackedVector2Array()
			moved.resize(poly.size())
			for i in poly.size():
				moved[i] = poly[i] + Vector2(dx, 0.0)
			draw_colored_polygon(moved, color)


func _draw_rects(rects: Array[Rect2], offset: float, color: Color) -> void:
	var shift := fposmod(offset, TILE)
	for k in range(-1, 2):
		var dx := k * TILE - shift
		for rect in rects:
			draw_rect(Rect2(rect.position + Vector2(dx, 0.0), rect.size), color)


func _draw_flickering_slits(slits: Array[Rect2], offset: float, color: Color, base_alpha: float) -> void:
	var shift := fposmod(offset, TILE)
	for k in range(-1, 2):
		var dx := k * TILE - shift
		for slit in slits:
			var flicker := 0.75 + 0.25 * sin(clock * 4.2 + slit.position.x * 0.37 + slit.position.y)
			draw_rect(Rect2(slit.position + Vector2(dx, 0.0), slit.size), Color(color, base_alpha * flicker))


func _draw_abyss_mist(cam: Vector2) -> void:
	# Distant ruined bridge pillars in the chasm
	var pillar_spacing := 180.0
	var shift := fposmod(cam.x * 0.36, pillar_spacing)
	for i in range(-1, 7):
		var px := i * pillar_spacing - shift
		draw_rect(Rect2(px, HORIZON, 24.0, H - HORIZON), Color(0.04, 0.02, 0.05, 0.85))
		draw_rect(Rect2(px - 4.0, HORIZON, 32.0, 6.0), Color(0.08, 0.04, 0.08, 0.7))

	# Rolling mist layers
	for layer in 5:
		var t := float(layer) / 4.0
		var y := HORIZON + 18.0 + t * 155.0
		var drift := sin(clock * (0.35 + t * 0.2) + layer * 1.7) * 28.0
		draw_rect(Rect2(0.0, y + drift * 0.12, W, 38.0 + t * 24.0), Color(0.14, 0.06, 0.11, 0.07 + 0.04 * (1.0 - t)))

	# Subtle blood-gold horizon rim
	draw_line(Vector2(0.0, HORIZON), Vector2(W, HORIZON), Color(Palette.BLOOD, 0.55), 1.5)


func _draw_embers() -> void:
	for i in embers.size():
		var e := embers[i]
		var y := fposmod(e.y - clock * (14.0 + (i % 5) * 4.0), H)
		var x := fposmod(e.x + sin(clock * 1.4 + i) * 14.0, W)
		var alpha := 0.2 + 0.35 * (0.5 + 0.5 * sin(clock * 2.5 + i))
		draw_circle(Vector2(x, y), 1.3, Color(Palette.EMBER, alpha))
