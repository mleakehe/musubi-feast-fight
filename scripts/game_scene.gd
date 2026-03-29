## GameScene - Main gameplay scene controller.
## Connects assembly, throwing, Joshy Boy spawning, and UI together.
extends Node2D

# --- Node References ---
@onready var assembly: Control = $CanvasLayer/MusubiAssembly
@onready var throw_controller: Node2D = $ThrowController
@onready var wave_spawner: Node2D = $WaveSpawner
@onready var hud: CanvasLayer = $HUD
@onready var score_label: Label = $HUD/ScoreLabel
@onready var combo_label: Label = $HUD/ComboLabel
@onready var coins_label: Label = $HUD/CoinsLabel
@onready var wave_label: Label = $HUD/WaveLabel
@onready var message_label: Label = $HUD/MessageLabel
@onready var pause_button: Button = $HUD/PauseButton

var is_endless: bool = false

func _ready() -> void:
	_connect_signals()
	_start_game()

func _connect_signals() -> void:
	# Assembly → Throw Controller
	assembly.musubi_ready.connect(_on_musubi_ready)

	# Throw Controller feedback
	throw_controller.throw_completed.connect(_on_throw_completed)

	# Wave Spawner
	wave_spawner.wave_started.connect(_on_wave_started)
	wave_spawner.wave_ended.connect(_on_wave_ended)

	# Game Manager signals
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.combo_changed.connect(_on_combo_changed)
	GameManager.coins_changed.connect(_on_coins_changed)

	# Pause
	pause_button.pressed.connect(_on_pause_pressed)

func _start_game() -> void:
	GameManager.start_game(is_endless)
	_update_hud()

	if is_endless:
		wave_spawner.start_endless_mode()
		wave_label.text = "FEAST RUSH!"
	else:
		wave_spawner.start_wave(1)

# --- Signal Handlers ---
func _on_musubi_ready(musubi_type: String, spawn_pos: Vector2) -> void:
	throw_controller.set_musubi_ready(spawn_pos)
	_show_message("Throw it! 🎯", Color.YELLOW)

func _on_throw_completed(hit: bool) -> void:
	if hit:
		_show_message(GameManager.get_hit_message(), Color.GREEN)
		# Check for combo messages
		var combo_msg := GameManager.get_combo_message()
		if combo_msg != "":
			await get_tree().create_timer(0.5).timeout
			_show_message(combo_msg, Color(1, 0.8, 0))
	else:
		_show_message(GameManager.get_miss_message(), Color(0.5, 0.8, 1.0))

func _on_wave_started(wave_number: int) -> void:
	wave_label.text = "Wave " + str(wave_number)
	_show_message("Wave " + str(wave_number) + " - Here comes Joshy Boy!", Color.WHITE)

func _on_wave_ended(wave_number: int) -> void:
	_show_message("Wave " + str(wave_number) + " complete! Great job! 🌟", Color.GREEN)

	# Brief pause between waves
	await get_tree().create_timer(2.0).timeout

	if wave_number < 7 or is_endless:
		wave_spawner.start_wave(wave_number + 1)
	else:
		_game_victory()

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: " + str(new_score)
	# Pop animation on score change
	var tween := create_tween()
	tween.tween_property(score_label, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(score_label, "scale", Vector2(1.0, 1.0), 0.15)

func _on_combo_changed(new_combo: int) -> void:
	if new_combo > 0:
		combo_label.text = "Combo x" + str(new_combo) + "!"
		combo_label.visible = true
		var tween := create_tween()
		tween.tween_property(combo_label, "scale", Vector2(1.4, 1.4), 0.1)
		tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.15)
	else:
		combo_label.visible = false

func _on_coins_changed(new_coins: int) -> void:
	coins_label.text = "Coins: " + str(new_coins)

# --- UI Helpers ---
func _show_message(text: String, color: Color) -> void:
	message_label.text = text
	message_label.modulate = color
	message_label.visible = true
	var tween := create_tween()
	tween.tween_property(message_label, "modulate:a", 1.0, 0.15)
	tween.tween_interval(1.5)
	tween.tween_property(message_label, "modulate:a", 0.0, 0.5)

func _update_hud() -> void:
	score_label.text = "Score: " + str(GameManager.score)
	coins_label.text = "Coins: " + str(GameManager.coins)
	combo_label.visible = false

func _on_pause_pressed() -> void:
	get_tree().paused = !get_tree().paused

func _game_victory() -> void:
	GameManager.end_game()
	_show_message("YOU WIN! Joshy Boy surrenders! 🎉🌟🎊", Color(1, 0.9, 0.3))
	# Transition to victory screen after delay
	await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
