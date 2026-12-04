class_name Backdrop
extends Node2D

## Parallax neon city behind every screen. It lives in a CanvasLayer at
## negative layer, so it is drawn in screen space and scrolls with the camera.

const W := 960.0
const H := 540.0
const HORIZON := 330.0
const TILE := 1100.0

var world: World
var stars := PackedVector2Array()
var far_city: Array[Rect2] = []
var near_city: Array[Rect2] = []
var cyan_windows: Array[Rect2] = []
var magenta_windows: Array[Rect2] = []
var clock := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 90:
		stars.append(Vector2(rng.randf() * W, rng.randf() * HORIZON))
	far_city = _skyline(rng, 90.0, 210.0)
	near_city = _skyline(rng, 60.0, 170.0)
	for building in near_city:
		var rows := int(building.size.y / 16.0)
		for row in rows:
			for column in 2:
				if rng.randf() < 0.35:
					var window := Rect2(
						building.position.x + 8.0 + column * (building.size.x * 0.45),
						building.position.y + 10.0 + row * 16.0,
						5.0,
						7.0
					)
					if rng.randf() < 0.5:
						cyan_windows.append(window)
					else:
						magenta_windows.append(window)


func _process(delta: float) -> void:
	clock += delta
	queue_redraw()


func _skyline(rng: RandomNumberGenerator, min_h: float, max_h: float) -> Array[Rect2]:
	var result: Array[Rect2] = []
	var x := 0.0
	while x < TILE:
		var w := rng.randf_range(30.0, 70.0)
		var h := rng.randf_range(min_h, max_h)
		result.append(Rect2(x, HORIZON - h, w, h))
		x += w + rng.randf_range(4.0, 18.0)
	return result


func _draw() -> void:
	var cam := Vector2.ZERO
	if world and world.camera:
		cam = world.camera.get_screen_center_position()

	for i in 24:
		var t := float(i) / 23.0
		draw_rect(Rect2(0.0, i * 22.5, W, 23.0), Color(0.03, 0.01, 0.08).lerp(Color(0.2, 0.03, 0.16), t))

	for star in stars:
		var twinkle := 0.5 + 0.5 * sin(clock * 1.7 + star.x)
		draw_circle(star, 1.1, Color(0.9, 0.85, 1.0, 0.25 + 0.5 * twinkle))

	_draw_sun()

	_draw_city(far_city, cam.x * 0.12, Color(0.07, 0.03, 0.13))
	_draw_city(near_city, cam.x * 0.3, Color(0.05, 0.02, 0.1))
	_draw_windows(cyan_windows, cam.x * 0.3, Palette.CYAN)
	_draw_windows(magenta_windows, cam.x * 0.3, Palette.MAGENTA)

	draw_rect(Rect2(0.0, HORIZON, W, H - HORIZON), Color(0.02, 0.01, 0.04, 0.95))
	_draw_grid(cam)


func _draw_sun() -> void:
	var center := Vector2(W * 0.76, 150.0 + sin(clock * 0.6) * 5.0)
	var radius := 110.0
	draw_circle(center, radius * 1.3, Color(0.85, 0.2, 0.58, 0.06))
	var y := -radius
	while y < radius:
		var half := sqrt(radius * radius - y * y)
		var t := (y + radius) / (2.0 * radius)
		var color := Color(0.85, 0.66, 0.36).lerp(Color(0.85, 0.2, 0.58), t)
		var striped := y > 0.0 and fmod(y, 13.0) < 4.0
		if not striped:
			draw_rect(Rect2(center.x - half, center.y + y, half * 2.0, 2.0), color)
		y += 2.0


func _draw_city(buildings: Array[Rect2], offset: float, color: Color) -> void:
	var shift := fposmod(offset, TILE)
	for k in range(-1, 2):
		var dx := k * TILE - shift
		for building in buildings:
			draw_rect(Rect2(building.position + Vector2(dx, 0.0), building.size), color)


func _draw_windows(windows: Array[Rect2], offset: float, color: Color) -> void:
	var shift := fposmod(offset, TILE)
	for k in range(-1, 2):
		var dx := k * TILE - shift
		for window in windows:
			draw_rect(Rect2(window.position + Vector2(dx, 0.0), window.size), Color(color, 0.7))


func _draw_grid(cam: Vector2) -> void:
	var vanish := Vector2(W * 0.5, HORIZON)
	var shift := fposmod(cam.x * 0.42, 160.0)
	for k in range(-14, 15):
		var bottom_x := W * 0.5 + k * 160.0 - shift
		draw_line(vanish, Vector2(bottom_x, H), Color(Palette.CYAN, 0.2), 1.0)
	for i in range(1, 12):
		var t := pow(float(i) / 11.0, 2.0)
		var y := HORIZON + t * (H - HORIZON)
		draw_line(Vector2(0.0, y), Vector2(W, y), Color(Palette.CYAN, 0.14 + 0.1 * t), 1.0)
	draw_line(Vector2(0.0, HORIZON), Vector2(W, HORIZON), Color(Palette.MAGENTA, 0.6), 2.0)
