class_name LevelOne
extends RefCounted

## Estancia I. Positions are world-space centres. Spikes and enemies are generated per attempt.

const WIDTH := 3840.0
const HEIGHT := 540.0
const SPAWN := Vector2(100, 400)
const PORTAL := Vector2(3730, 380)

## [x, y, w, h, accent]
const PLATFORMS := [
	[430, 490, 860, 44, "gold"],
	[1310, 490, 620, 44, "gold"],
	[2060, 490, 560, 44, "gold"],
	[2740, 490, 480, 44, "gold"],
	[3490, 490, 700, 44, "gold"],
	[940, 392, 150, 22, "blood"],
	[1180, 372, 170, 22, "gold"],
	[1690, 410, 150, 22, "ember"],
	[1900, 348, 150, 22, "gold"],
	[2110, 286, 150, 22, "blood"],
	[2960, 380, 150, 22, "gold"],
	[3330, 356, 190, 22, "ember"],
]

## [x, y, w, h, toX, duration in seconds]
const MOVERS := [
	[2420, 404, 150, 22, 2620, 2.6],
]

## [x, y]
const SHARDS := [
	[700, 410], [940, 330], [1140, 410], [1270, 410], [1480, 410],
	[1690, 345], [1900, 285], [2110, 225], [2240, 420], [2510, 330],
	[2740, 410], [2930, 410], [3330, 295], [3450, 410],
]

## Ground segments where spikes and walking wraiths may appear. The gaps
## between them are never used, so every generated layout stays crossable.
const FLOOR_SEGMENTS := [
	[260.0, 820.0],
	[1020.0, 1600.0],
	[1800.0, 2320.0],
	[2710.0, 2960.0],
	[3160.0, 3560.0],
]
const FLOOR_TOP := 468.0
const FLOOR_Y := 422.0
const AIR_Y_MIN := 260.0
const AIR_Y_MAX := 330.0


## Builds the random obstacles and enemies for one attempt.
## Returns { "spikes": [[x, y, w], ...], "enemies": [[x, y, minX, maxX, speed, phase], ...] }.
static func generate(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return {
		"spikes": _spikes(rng),
		"enemies": _enemies(rng),
	}


static func _spikes(rng: RandomNumberGenerator) -> Array:
	var spikes := []
	var target := rng.randi_range(3, 6)
	var attempts := 0
	while spikes.size() < target and attempts < 80:
		attempts += 1
		var segment: Array = FLOOR_SEGMENTS[rng.randi_range(0, FLOOR_SEGMENTS.size() - 1)]
		var width := float(rng.randi_range(80, 130))
		var x := rng.randf_range(segment[0] + width * 0.5, segment[1] - width * 0.5)
		if _has_room(spikes, x, width):
			spikes.append([x, FLOOR_TOP, width])
	_fill_minimum(spikes, 3)
	return spikes


## Guarantees at least `minimum` spikes by scanning the ground for safe slots.
static func _fill_minimum(spikes: Array, minimum: int) -> void:
	if spikes.size() >= minimum:
		return
	for segment in FLOOR_SEGMENTS:
		var x: float = float(segment[0]) + 45.0
		while x <= float(segment[1]) - 45.0:
			if _has_room(spikes, x, 80.0):
				spikes.append([x, FLOOR_TOP, 80.0])
				if spikes.size() >= minimum:
					return
			x += 15.0


static func _has_room(spikes: Array, x: float, width: float) -> bool:
	for spike in spikes:
		if absf(x - spike[0]) < (width + spike[2]) * 0.5 + 60.0:
			return false
	for shard in SHARDS:
		if absf(x - shard[0]) < width * 0.5 + 34.0:
			return false
	for mover in MOVERS:
		if absf(x - mover[4]) < (width + mover[2]) * 0.5 + 30.0 or absf(x - mover[0]) < (width + mover[2]) * 0.5 + 30.0:
			return false
	return true


static func _enemies(rng: RandomNumberGenerator) -> Array:
	var enemies := []
	var count := rng.randi_range(4, 6)
	for i in count:
		var speed := rng.randf_range(46.0, 74.0)
		var phase := rng.randf_range(0.0, TAU)
		if rng.randf() < 0.6:
			var segment: Array = FLOOR_SEGMENTS[rng.randi_range(0, FLOOR_SEGMENTS.size() - 1)]
			var band := minf(rng.randf_range(180.0, 300.0), segment[1] - segment[0])
			var min_x := rng.randf_range(segment[0], segment[1] - band)
			var max_x := min_x + band
			enemies.append([rng.randf_range(min_x, max_x), FLOOR_Y, min_x, max_x, speed, phase])
		else:
			var min_air := rng.randf_range(900.0, 3300.0)
			var max_air := min_air + rng.randf_range(200.0, 260.0)
			var air_y := rng.randf_range(AIR_Y_MIN, AIR_Y_MAX)
			enemies.append([rng.randf_range(min_air, max_air), air_y, min_air, max_air, speed, phase])
	return enemies
