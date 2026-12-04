extends Node2D

## Game flow: menu, run, pause and results. Rules (hazards, shards, portal,
## abyss) are checked here every frame while a run is active.

enum State { MENU, PLAYING, PAUSED, OVER }

const SHARD_POINTS := 25
const WRAITH_POINTS := 50
const DEATH_HOLD := 0.9
const WIN_HOLD := 1.05
const SPIKE_REASON := "EMPALADO EN LAS AGUJAS"
const WRAITH_REASON := "DEVORADO POR LOS ESPECTROS"
const ABYSS_REASON := "PERDIDO EN EL ABISMO"
const GATE_REASON := "EL PORTAL CEDE"

var state := State.MENU
var world: World
var hud: Hud
var backdrop: Backdrop
var score := 0
var collected := 0
var total := 0
var elapsed := 0.0
var dead := false
var won := false
var run_id := 0
var run_seed := 0
var debug_seed := 0
var debug_stage := ""
var shot_path := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()

	var backdrop_layer := CanvasLayer.new()
	backdrop_layer.layer = -10
	add_child(backdrop_layer)
	backdrop = Backdrop.new()
	backdrop_layer.add_child(backdrop)

	world = World.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.visible = false
	add_child(world)
	backdrop.world = world

	hud = Hud.new()
	add_child(hud)
	hud.action_requested.connect(_on_hud_action)

	_parse_args()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_pause(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		Sound.toggle_mute()
		return
	if event.is_action_pressed("fullscreen"):
		_toggle_fullscreen()
		return

	match state:
		State.MENU:
			if event.is_action_pressed("confirm"):
				_start_run()
		State.PLAYING:
			if event.is_action_pressed("retry") and dead:
				_start_run()
			elif event.is_action_pressed("pause") and not dead and not won:
				_pause(true)
		State.PAUSED:
			if event.is_action_pressed("pause"):
				_pause(false)
		State.OVER:
			if event.is_action_pressed("retry") or event.is_action_pressed("confirm"):
				_start_run()
			elif event.is_action_pressed("menu"):
				_go_menu()


func _process(delta: float) -> void:
	if state != State.PLAYING or dead or won or world.player == null:
		return

	elapsed += delta
	var player := world.player
	var box := Rect2(player.position + Vector2(-13, -26), Vector2(26, 52))
	var slash := player.slash_box()

	for wraith in world.wraiths:
		if wraith.slain:
			continue
		var wraith_box := Rect2(wraith.position + Vector2(-17, -18), Vector2(34, 48))
		if player.is_slashing() and wraith_box.intersects(slash):
			_slay_wraith(wraith, player.facing)
		elif wraith_box.intersects(box):
			_die(WRAITH_REASON, true)
			return

	for spike in world.spikes:
		if spike.intersects(box):
			_die(SPIKE_REASON)
			return

	if player.position.y > LevelOne.HEIGHT + 140.0:
		_die(ABYSS_REASON)
		return

	if player.position.distance_to(LevelOne.PORTAL) < 46.0:
		_win()
		return

	for shard in world.shards:
		if not shard.taken and player.position.distance_to(shard.position) < 26.0:
			_take_shard(shard)

	hud.update_stats(score, collected, total, elapsed, player.dash_ratio())


func _start_run() -> void:
	if state == State.PAUSED or (state == State.PLAYING and not dead):
		return

	run_id += 1
	get_tree().paused = false
	score = 0
	collected = 0
	elapsed = 0.0
	dead = false
	won = false

	run_seed = debug_seed if debug_seed != 0 else randi()
	world.build(run_seed)
	world.visible = true
	total = world.shards.size()

	var player := world.player
	player.jumped.connect(_on_jumped)
	player.dashed.connect(_on_dashed)
	player.landed.connect(_on_landed)
	player.ghost.connect(_on_ghost)

	state = State.PLAYING
	hud.show_play()
	hud.update_stats(0, 0, total, 0.0, 1.0)
	hud.fade_in(0.36)
	Sound.play("select")
	Sound.start_music()


func _go_menu() -> void:
	run_id += 1
	get_tree().paused = false
	state = State.MENU
	world.clear()
	world.visible = false
	hud.show_menu()


func _pause(on: bool) -> void:
	if on:
		if state != State.PLAYING or dead or won:
			return
		state = State.PAUSED
		get_tree().paused = true
	else:
		if state != State.PAUSED:
			return
		state = State.PLAYING
		get_tree().paused = false
	hud.show_pause(on)


func _die(reason: String, by_wraith := false) -> void:
	if dead or won:
		return
	dead = true
	var player := world.player
	player.stop()
	Sound.play("wraith" if by_wraith else "hurt")
	Effects.burst(world, player.position, 30, Palette.BLOOD_BRIGHT)
	world.shake(10.0, 0.24)
	hud.flash(Palette.BLOOD, 0.34, 0.16)
	player.fall_apart()

	var id := run_id
	await get_tree().create_timer(DEATH_HOLD).timeout
	if id == run_id:
		_show_results(reason)


func _win() -> void:
	if dead or won:
		return
	won = true
	var player := world.player
	player.stop()
	Sound.play("win")
	Effects.burst(world, LevelOne.PORTAL, 46, Palette.GOLD_BRIGHT)
	hud.flash(Palette.GOLD, 0.25, 0.22)
	player.vanish()

	var id := run_id
	await get_tree().create_timer(WIN_HOLD).timeout
	if id == run_id:
		_show_results(GATE_REASON)


func _show_results(reason: String) -> void:
	state = State.OVER
	world.visible = false
	hud.show_results(won, reason, score, collected, total, elapsed)


func _slay_wraith(wraith: Wraith, hit_dir: float) -> void:
	wraith.slay(hit_dir)
	score += WRAITH_POINTS
	Sound.play("slash_hit")
	world.shake(6.0, 0.14)
	hud.flash(Palette.GOLD, 0.12, 0.1)
	Effects.burst(world, wraith.position, 20, Palette.BLOOD_BRIGHT)
	Effects.burst(world, wraith.position, 10, Palette.GOLD_BRIGHT)


func _take_shard(shard: Shard) -> void:
	shard.collect()
	collected += 1
	score += SHARD_POINTS
	Sound.play("orb")
	Effects.burst(world, shard.position, 10, Palette.GOLD_BRIGHT)


func _on_jumped(air: bool) -> void:
	Sound.play("double" if air else "jump")
	if air:
		Effects.burst(world, world.player.position + Vector2(0, 22), 10, Palette.BONE_DIM)


func _on_dashed() -> void:
	Sound.play("dash")
	world.shake(3.0, 0.11)


func _on_landed() -> void:
	Sound.play("land")
	world.shake(2.0, 0.07)
	Effects.burst(world, world.player.position + Vector2(0, 26), 6, Palette.BONE_DIM)


func _on_ghost(at: Vector2, flip: float) -> void:
	var ghost_art := Art.new()
	ghost_art.kind = "player"
	ghost_art.position = at
	ghost_art.scale = Vector2(flip, 1.0)
	ghost_art.modulate = Color(Palette.BLOOD_BRIGHT, 0.42)
	world.add_child(ghost_art)
	var tween := ghost_art.create_tween()
	tween.set_parallel(true)
	tween.tween_property(ghost_art, "modulate:a", 0.0, 0.22)
	tween.tween_property(ghost_art, "scale", Vector2(flip * 0.8, 0.8), 0.22)
	tween.chain().tween_callback(ghost_art.queue_free)


func _on_hud_action(action: String) -> void:
	if action == "start":
		_start_run()


func _toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _setup_input() -> void:
	_bind("move_left", [KEY_A, KEY_LEFT])
	_bind("move_right", [KEY_D, KEY_RIGHT])
	_bind("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_bind("dash", [KEY_SHIFT])
	_bind("pause", [KEY_ESCAPE, KEY_P])
	_bind("menu", [KEY_ESCAPE])
	_bind("retry", [KEY_R])
	_bind("confirm", [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE])
	_bind("mute", [KEY_M])
	_bind("fullscreen", [KEY_F11])


func _bind(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


## Development hooks: `-- --stage=<menu|play|pause|lost|win|over> --shot=<file.png>`
## render one screen, save it and quit. Ignored in normal play.
func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):
			debug_stage = arg.trim_prefix("--stage=")
		elif arg.begins_with("--shot="):
			shot_path = arg.trim_prefix("--shot=")
		elif arg.begins_with("--seed="):
			debug_seed = int(arg.trim_prefix("--seed="))
	if debug_stage != "":
		_run_debug_stage()


func _teleport_for_test(target: String) -> void:
	var player := world.player
	match target:
		"wraith":
			player.position = world.wraiths[0].position
		"spike":
			player.position = Vector2(world.spikes[0].get_center().x, 430.0)
		"shard":
			player.position = world.shards[0].position
		"portal":
			player.position = LevelOne.PORTAL
		"abyss":
			player.position = Vector2(1500.0, 700.0)


func _run_debug_stage() -> void:
	await get_tree().create_timer(0.5).timeout
	match debug_stage:
		"play":
			_start_run()
		"pause":
			_start_run()
			await get_tree().create_timer(0.8).timeout
			_pause(true)
		"wraith", "spike", "shard", "portal", "abyss":
			_start_run()
			await get_tree().create_timer(0.8).timeout
			_teleport_for_test(debug_stage)
		"layout":
			var signatures := {}
			var valid := true
			for s in range(1, 41):
				var layout := LevelOne.generate(s)
				signatures[str(layout)] = true
				for spike in layout["spikes"]:
					var inside := false
					for segment in LevelOne.FLOOR_SEGMENTS:
						if spike[0] - spike[2] * 0.5 >= segment[0] and spike[0] + spike[2] * 0.5 <= segment[1]:
							inside = true
					valid = valid and inside
					for shard in LevelOne.SHARDS:
						if absf(spike[0] - shard[0]) < spike[2] * 0.5 + 34.0:
							valid = false
				valid = valid and layout["spikes"].size() >= 3 and layout["enemies"].size() >= 4
			print("LAYOUT seeds=40 distinct=%d valid=%s sample=%s" % [signatures.size(), valid, str(LevelOne.generate(7))])
		"slay":
			_start_run()
			await get_tree().create_timer(0.8).timeout
			var target := world.wraiths[0]
			world.player.position = target.position + Vector2(-40.0, 0.0)
			await get_tree().create_timer(0.1).timeout
			Input.action_press("dash")
			await get_tree().create_timer(0.05).timeout
			Input.action_release("dash")
			print("SLAY slain=%s score=%d dead=%s" % [target.slain, score, dead])
		"run":
			_start_run()
			await get_tree().create_timer(0.8).timeout
			var player := world.player
			Input.action_press("move_right")
			await get_tree().create_timer(1.0).timeout
			Input.action_release("move_right")
			print("RUN x=%.0f y=%.0f floor=%s" % [player.position.x, player.position.y, player.is_on_floor()])
			Input.action_press("jump")
			await get_tree().create_timer(0.05).timeout
			Input.action_release("jump")
			print("JUMP vy=%.0f" % player.velocity.y)
			await get_tree().create_timer(0.5).timeout
			Input.action_press("dash")
			await get_tree().create_timer(0.05).timeout
			Input.action_release("dash")
			print("DASH dashing=%s facing=%.0f" % [player.dashing, player.facing])
		"over":
			_start_run()
			await get_tree().create_timer(0.3).timeout
			_show_results(WRAITH_REASON)

	await get_tree().create_timer(2.6).timeout
	await RenderingServer.frame_post_draw
	print("STAGE %s state=%d dead=%s won=%s score=%d shards=%d/%d" % [debug_stage, state, dead, won, score, collected, total])
	if shot_path != "":
		get_viewport().get_texture().get_image().save_png(shot_path)
	get_tree().quit()
