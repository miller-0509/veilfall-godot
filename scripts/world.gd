class_name World
extends Node2D

## Builds Sector 01 from LevelOne and owns every physical object in the run.

var player: Player
var camera: Camera2D
var shards: Array[Shard] = []
var wraiths: Array[Wraith] = []
var spikes: Array[Rect2] = []
var shake_tween: Tween


func build(seed_value: int) -> void:
	clear()
	var layout := LevelOne.generate(seed_value)

	for platform in LevelOne.PLATFORMS:
		_attach(StaticBody2D.new(), Vector2(platform[0], platform[1]), Vector2(platform[2], platform[3]), platform[4])

	for mover in LevelOne.MOVERS:
		_build_mover(mover)

	for shard_spec in LevelOne.SHARDS:
		var shard := Shard.new()
		shard.position = Vector2(shard_spec[0], shard_spec[1])
		add_child(shard)
		shards.append(shard)

	for spike_spec in layout["spikes"]:
		var spike := Art.new()
		spike.kind = "spike"
		spike.size = Vector2(spike_spec[2], 22.0)
		spike.position = Vector2(spike_spec[0], spike_spec[1])
		add_child(spike)
		spikes.append(Rect2(spike_spec[0] - spike_spec[2] * 0.5, spike_spec[1] - 22.0, spike_spec[2], 22.0))

	var enemies: Array = layout["enemies"]
	for i in enemies.size():
		var wraith := Wraith.new()
		wraith.setup(enemies[i], 1.0 if i % 2 == 0 else -1.0)
		add_child(wraith)
		wraiths.append(wraith)

	var portal := Art.new()
	portal.kind = "portal"
	portal.animated = true
	portal.position = LevelOne.PORTAL
	add_child(portal)

	player = Player.new()
	player.position = LevelOne.SPAWN
	add_child(player)

	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(LevelOne.WIDTH)
	camera.limit_bottom = int(LevelOne.HEIGHT)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)
	camera.make_current()


func clear() -> void:
	if shake_tween:
		shake_tween.kill()
		shake_tween = null
	for child in get_children():
		remove_child(child)
		child.free()
	shards.clear()
	wraiths.clear()
	spikes.clear()
	player = null
	camera = null


func shake(strength: float, duration: float) -> void:
	if not is_instance_valid(camera):
		return
	if shake_tween:
		shake_tween.kill()
	shake_tween = create_tween()
	for i in 5:
		shake_tween.tween_property(camera, "offset", Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength, duration / 5.0)
	shake_tween.tween_property(camera, "offset", Vector2.ZERO, 0.04)


func _attach(body: CollisionObject2D, center: Vector2, size: Vector2, accent: String) -> void:
	body.position = center
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)

	var art := Art.new()
	art.kind = "deck"
	art.size = size
	art.accent = Palette.accent(accent)
	body.add_child(art)

	add_child(body)


func _build_mover(spec: Array) -> void:
	var body := AnimatableBody2D.new()
	var start := Vector2(spec[0], spec[1])
	var target := Vector2(spec[4], spec[1])
	var duration: float = spec[5]
	_attach(body, start, Vector2(spec[2], spec[3]), "ember")

	var tween := body.create_tween().set_loops()
	tween.tween_property(body, "position", target, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(body, "position", start, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
