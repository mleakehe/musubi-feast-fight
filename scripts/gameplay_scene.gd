## GameplayScene - Main gameplay scene connecting all systems together.
## Kitchen counter on bottom, Joshy Boy sneaking from sides, throw musubis to stop him!
extends Node2D

# --- Node References ---
@onready var assembly: Control = $UI/MusubiAssembly
@onready var throw_controller: Node2D = $ThrowController
@onready var wave_spawner: Node2D = $WaveSpawner
@onready var score_label: Label = $UI/HUD/ScoreLabel
@onready var combo_label: Label = $UI/HUD/ComboLabel
@onready var coins_label: Label = $UI/HUD/CoinsLabel
@onready var wave_label: Label = $UI/HUD/WaveLabel
@onready var message_popup: Label = $UI/MessagePopup
@onready var pause_button: Button = $UI/HUD/PauseButton

var is_paused: bool = false

func _ready() -> void:
	# Connect assembly to throw controller
	assembly.musubi_ready.connect(_on_musubi_ready)

	# Connect throw results
	throw_controller.throw_completed.connect(_on_throw_completed)

	# Connect wave spawner
	wave_spawner.wave_started.connect(_on_wave_started)
	wave_spawner.wave_ended.connect(_on_wave_ended)

	# Connect game manager signals
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.combo_changed.connect(_on_combo_changed)
	GameManager.coins_changed.connect(_on_coins_changed)

	# Connect pause button
	pause_button.pressed.connect(_toggle_pause)

	# Start the game!
	GameManager.start_game()
	_update_hud()
	wave_spawner.start_wave(1)

# --- Assembly → Throw Pipeline ---
func _on_musubi_ready(musubi_type: String, spawn_pos: Vector2) -> void:
	throw_controller.set_musubi_ready(true)
	throw_controller.throw_origin = spawn_pos
	_show_message("Throw it at Joshy Boy! 🎯")

func _on_throw_completed(hit: bool) -> void:
	if hit:
		_show_message(GameManager.get_hit_message())
		var combo_msg := GameManager.get_combo_message()
		if combo_msg != "":
			# Show combo message with extra flair
			await get_tree().create_timer(0.3).timeout
			_show_message(combo_msg)
	else:
		_show_message(GameManager.get_miss_message())

	# Ready for next musubi assembly
	throw_controller.set_musubi_ready(false)

# --- Wave Management ---
func _on_wave_started(wave_number: int) -> void:
	wave_label.text = "Wave " + str(wave_number)
	_show_message("Wave " + str(wave_number) + " - Here comes Joshy Boy!")

func _on_wave_ended(wave_number: int) -> void:
	_show_message("Wave " + str(wave_number) + " complete! Great job! 🌟")

	# Short break, then next wave
	await get_tree().create_timer(3.0).timeout

	if GameManager.is_playing:
		wave_spawner.start_wave(wave_number + 1)

# --- HUD Updates ---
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
		# Rainbow flash for high combos
		if new_combo >= 5:
			combo_label.modulate = Color(1, 0.8, 0.2)
		else:
			combo_label.modulate = Color.WHITE
	else:
		combo_label.visible = false

func _on_coins_changed(new_coins: int) -> void:
	coins_label.text = str(new_coins) + " coins"

func _update_hud() -> void:
	score_label.text = "Score: " + str(GameManager.score)
	coins_label.text = str(GameManager.coins) + " coins"
	wave_label.text = "Wave " + str(GameManager.current_wave)
	combo_label.visible = false

# --- Message Popup ---
func _show_message(text: String) -> void:
	message_popup.text = text
	message_popup.visible = true
	message_popup.modulate = Color.WHITE

	var tween := create_tween()
	tween.tween_property(message_popup, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(message_popup, "scale", Vector2(1.0, 1.0), 0.1)
	tween.tween_interval(1.5)
	tween.tween_property(message_popup, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): message_popup.visible = false)

# --- Pause ---
func _toggle_pause() -> void:
	is_paused = not is_paused
	get_tree().paused = is_paused
	pause_button.text = "Play" if is_paused else "Pause"
