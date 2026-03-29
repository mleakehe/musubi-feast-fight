## WaveSpawner - Manages waves of Joshy Boy appearances.
## He gets faster and sillier as levels progress.
extends Node2D

signal wave_started(wave_number: int)
signal wave_ended(wave_number: int)
signal all_waves_complete()

# --- Wave Configuration ---
@export var joshy_scene: PackedScene
@export var kitchen_target: Vector2 = Vector2(360, 600)

# --- Wave State ---
var current_wave: int = 0
var joshys_in_wave: int = 0
var joshys_defeated: int = 0
var joshys_active: Array[Node] = []
var is_spawning: bool = false

# --- Wave Definitions ---
# Each wave: { count, speed_mult, health, delay_between, simultaneous }
var wave_defs: Array[Dictionary] = [
	{"count": 2, "speed_mult": 1.0, "health": 1, "delay": 3.0, "simultaneous": 1},
	{"count": 3, "speed_mult": 1.1, "health": 1, "delay": 2.5, "simultaneous": 1},
	{"count": 3, "speed_mult": 1.2, "health": 2, "delay": 2.5, "simultaneous": 1},
	{"count": 4, "speed_mult": 1.3, "health": 2, "delay": 2.0, "simultaneous": 2},
	{"count": 5, "speed_mult": 1.4, "health": 2, "delay": 2.0, "simultaneous": 2},
	{"count": 5, "speed_mult": 1.5, "health": 3, "delay": 1.5, "simultaneous": 2},
	{"count": 6, "speed_mult": 1.6, "health": 3, "delay": 1.5, "simultaneous": 3},
	{"count": 8, "speed_mult": 1.8, "health": 3, "delay": 1.2, "simultaneous": 3},
]

# --- Costumes for progression ---
var costumes_by_wave: Dictionary = {
	1: "default",
	3: "chef_hat",
	5: "beach_clothes",
	7: "superhero_cape",
}

func _ready() -> void:
	pass

func start_wave(wave_number: int) -> void:
	current_wave = wave_number
	var wave_def := _get_wave_def(wave_number)

	joshys_in_wave = wave_def["count"]
	joshys_defeated = 0
	joshys_active.clear()
	is_spawning = true

	wave_started.emit(wave_number)
	GameManager.current_wave = wave_number

	# Spawn Joshys with delays
	_spawn_wave(wave_def)

func _spawn_wave(wave_def: Dictionary) -> void:
	var spawned := 0
	while spawned < wave_def["count"] and is_spawning:
		# Spawn up to simultaneous limit
		var batch_size: int = mini(
			wave_def["simultaneous"],
			wave_def["count"] - spawned
		)

		for i in batch_size:
			_spawn_joshy(wave_def)
			spawned += 1

		# Wait between batches
		if spawned < wave_def["count"]:
			await get_tree().create_timer(wave_def["delay"]).timeout

func _spawn_joshy(wave_def: Dictionary) -> void:
	if not joshy_scene:
		push_warning("JoshyBoy scene not assigned to WaveSpawner!")
		return

	var joshy: CharacterBody2D = joshy_scene.instantiate()
	add_child(joshy)

	# Configure based on wave
	joshy.move_speed *= wave_def["speed_mult"]
	joshy.sneak_speed *= wave_def["speed_mult"]
	joshy.health_points = wave_def["health"]

	# Pick random entry side
	var sides := ["left", "right", "top"]
	var side := sides[randi() % sides.size()]

	# Randomize target slightly so multiple Joshys don't stack
	var offset := Vector2(randf_range(-100, 100), randf_range(-30, 30))
	joshy.enter_scene(side, kitchen_target + offset)

	# Connect signals
	joshy.surrendered.connect(_on_joshy_defeated.bind(joshy))
	joshy.tree_exited.connect(_on_joshy_removed.bind(joshy))

	joshys_active.append(joshy)

func _on_joshy_defeated(joshy: Node) -> void:
	joshys_defeated += 1

	# Bonus coins for defeating Joshy
	GameManager.add_coins(5)

	if joshys_defeated >= joshys_in_wave:
		_wave_complete()

func _on_joshy_removed(joshy: Node) -> void:
	joshys_active.erase(joshy)

func _wave_complete() -> void:
	is_spawning = false
	wave_ended.emit(current_wave)
	GameManager.advance_wave()

func _get_wave_def(wave_number: int) -> Dictionary:
	if wave_number <= wave_defs.size():
		return wave_defs[wave_number - 1]

	# Endless mode: scale beyond defined waves
	var base := wave_defs[-1].duplicate()
	var extra := wave_number - wave_defs.size()
	base["count"] += extra
	base["speed_mult"] += extra * 0.1
	base["delay"] = maxf(base["delay"] - extra * 0.1, 0.5)
	return base

# --- Endless Mode ---
func start_endless() -> void:
	current_wave = 0
	is_spawning = true
	_endless_loop()

func _endless_loop() -> void:
	while is_spawning:
		current_wave += 1
		start_wave(current_wave)

		# Wait for wave to finish
		await wave_ended

		# Short break between waves
		await get_tree().create_timer(2.0).timeout

func stop_spawning() -> void:
	is_spawning = false
	for joshy in joshys_active:
		if is_instance_valid(joshy):
			joshy.retreat()
