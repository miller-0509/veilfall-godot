class_name Wraith
extends Node2D

## Floating patroller. It moves between two x bounds, bobs vertically and
## kills the player on contact (the collision check lives in main.gd).

var min_x := 0.0
var max_x := 0.0
var speed := 0.0
var dir := 1.0
var base_y := 0.0
var phase := 0.0
var clock := 0.0
var slain := false
var art: Art


func setup(spec: Array, direction: float) -> void:
	position = Vector2(spec[0], spec[1])
	base_y = spec[1]
	min_x = spec[2]
	max_x = spec[3]
	speed = spec[4]
	phase = spec[5]
	dir = direction

	art = Art.new()
	art.kind = "wraith"
	art.animated = true
	add_child(art)


func _process(delta: float) -> void:
	clock += delta
	var s := clock * 4.0 + phase

	position.x += dir * speed * delta
	if position.x <= min_x:
		position.x = min_x
		dir = 1.0
	elif position.x >= max_x:
		position.x = max_x
		dir = -1.0

	position.y = base_y + sin(s) * 7.0
	rotation = deg_to_rad(sin(s * 0.6) * 2.2)
	art.scale.x = -1.0 if dir < 0.0 else 1.0
	art.modulate = Color(1, 1, 1, 0.94 + sin(s * 2.1) * 0.05)


func slay(hit_dir: float) -> void:
	if slain:
		return
	slain = true
	set_process(false)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position", position + Vector2(hit_dir * 26.0, -14.0), 0.22).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", hit_dir * 0.45, 0.22)
	tween.tween_property(self, "scale", Vector2(1.25, 0.55), 0.22)
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.chain().tween_callback(hide)
