class_name Player
extends CharacterBody2D

## Movement tuned to match the original slice: same speeds, jump arcs, coyote
## time, jump buffering, double jump and dash.

signal jumped(air: bool)
signal dashed
signal landed
signal ghost(at: Vector2, flip: float)

const GRAVITY := 1900.0
const MOVE_SPEED := 315.0
const JUMP_VELOCITY := -730.0
const AIR_JUMP_VELOCITY := -665.0
const DASH_SPEED := 650.0
const DASH_DURATION := 0.15
const SLASH_DURATION := 0.22
const DASH_COOLDOWN := 0.78
const COYOTE_TIME := 0.11
const JUMP_BUFFER := 0.13
const CUT_THRESHOLD := -280.0
const CUT_FACTOR := 0.55
const LAND_THRESHOLD := 240.0
const GHOST_INTERVAL := 0.032

var active := true
var facing := 1.0
var dashing := false
var dash_remaining := 0.0
var slash_remaining := 0.0
var dash_cooldown := 0.0
var coyote := 0.0
var jump_buffer := 0.0
var jumps_left := 1
var cutting_jump := false
var was_on_floor := false
var prev_vy := 0.0
var ghost_clock := 0.0
var squash: Node2D
var squash_tween: Tween
var art: Art


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26, 52)
	shape.shape = rect
	add_child(shape)

	squash = Node2D.new()
	add_child(squash)
	art = Art.new()
	art.kind = "player"
	art.animated = true
	squash.add_child(art)


func _physics_process(delta: float) -> void:
	if not active:
		return

	var left := Input.is_action_pressed("move_left")
	var right := Input.is_action_pressed("move_right")
	var jump_pressed := Input.is_action_just_pressed("jump")
	var dash_pressed := Input.is_action_just_pressed("dash")
	var on_floor := is_on_floor()

	if dash_cooldown > 0.0:
		dash_cooldown = maxf(0.0, dash_cooldown - delta)

	if slash_remaining > 0.0:
		slash_remaining = maxf(0.0, slash_remaining - delta)

	if dashing:
		dash_remaining -= delta
		if dash_remaining <= 0.0:
			_end_dash()

	jump_buffer = JUMP_BUFFER if jump_pressed else maxf(0.0, jump_buffer - delta)

	if on_floor:
		coyote = COYOTE_TIME
		jumps_left = 1
	else:
		coyote = maxf(0.0, coyote - delta)

	if jump_buffer > 0.0:
		if coyote > 0.0:
			_jump(JUMP_VELOCITY, false)
			coyote = 0.0
			jump_buffer = 0.0
		elif jumps_left > 0:
			jumps_left = 0
			jump_buffer = 0.0
			_jump(AIR_JUMP_VELOCITY, true)

	var jump_held := Input.is_action_pressed("jump")
	if cutting_jump and not jump_held and velocity.y < CUT_THRESHOLD:
		velocity.y *= CUT_FACTOR
		cutting_jump = false
	if on_floor:
		cutting_jump = false

	if dashing:
		velocity = Vector2(facing * DASH_SPEED, 0.0)
		ghost_clock -= delta
		if ghost_clock <= 0.0:
			ghost_clock = GHOST_INTERVAL
			ghost.emit(position, facing)
	else:
		velocity.y += GRAVITY * delta
		var direction := (1 if right else 0) - (1 if left else 0)
		if direction != 0:
			facing = float(direction)
		var responsiveness := 0.28 if on_floor else 0.15
		var factor := minf(1.0, (delta / (1.0 / 60.0)) * responsiveness)
		velocity.x = lerpf(velocity.x, direction * MOVE_SPEED, factor)

	if dash_pressed and not dashing and dash_cooldown <= 0.0:
		_start_dash()

	art.scale.x = facing
	art.slashing = is_slashing()
	art.slash_t = clampf(1.0 - slash_remaining / SLASH_DURATION, 0.0, 1.0) if is_slashing() else 0.0

	prev_vy = velocity.y
	move_and_slide()

	var now_on_floor := is_on_floor()
	if not was_on_floor and now_on_floor and prev_vy > LAND_THRESHOLD:
		_squash(Vector2(1.12, 0.88))
		landed.emit()
	was_on_floor = now_on_floor


func dash_ratio() -> float:
	return clampf(1.0 - dash_cooldown / DASH_COOLDOWN, 0.0, 1.0)


func is_slashing() -> bool:
	return slash_remaining > 0.0


func slash_box() -> Rect2:
	var reach := 46.0
	var left := position.x - 16.0 if facing > 0.0 else position.x - 16.0 - reach
	return Rect2(left, position.y - 30.0, 32.0 + reach, 60.0)


func stop() -> void:
	active = false
	dashing = false
	slash_remaining = 0.0
	art.slashing = false
	velocity = Vector2.ZERO


func fall_apart() -> void:
	stop()
	squash.modulate = Palette.BLOOD_BRIGHT
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(squash, "rotation_degrees", 92.0, 0.48).set_ease(Tween.EASE_IN)
	tween.tween_property(squash, "modulate:a", 0.15, 0.48)
	tween.tween_property(self, "position:y", position.y + 46.0, 0.48)


func vanish() -> void:
	stop()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(squash, "modulate:a", 0.0, 0.64)
	tween.tween_property(squash, "scale", Vector2(0.2, 0.2), 0.64)


func _jump(velocity_y: float, air: bool) -> void:
	velocity.y = velocity_y
	cutting_jump = true
	_squash(Vector2(0.86, 1.14))
	jumped.emit(air)


func _start_dash() -> void:
	dashing = true
	dash_remaining = DASH_DURATION
	slash_remaining = SLASH_DURATION
	dash_cooldown = DASH_COOLDOWN
	ghost_clock = 0.0
	velocity = Vector2(facing * DASH_SPEED, 0.0)
	dashed.emit()


func _end_dash() -> void:
	dashing = false
	velocity.x = facing * MOVE_SPEED * 0.85


func _squash(target: Vector2) -> void:
	if squash_tween:
		squash_tween.kill()
	squash.scale = Vector2.ONE
	squash_tween = create_tween()
	squash_tween.tween_property(squash, "scale", target, 0.04)
	squash_tween.tween_property(squash, "scale", Vector2.ONE, 0.04)
