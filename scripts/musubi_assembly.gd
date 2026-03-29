## MusubiAssembly - Handles the tap-to-assemble musubi system.
## Players tap ingredients in sequence: Rice → Spam → Nori to build a musubi.
## Big colorful buttons with animations, very forgiving for little fingers.
extends Control

signal musubi_ready(musubi_type: String, spawn_position: Vector2)

# --- Assembly State ---
enum Step { RICE, SPAM, NORI, COMPLETE }
var current_step: Step = Step.RICE
var current_musubi_type: String = "classic"
var is_assembling: bool = false

# --- Auto-Complete for Young Kids ---
@export var auto_complete_enabled: bool = false
@export var auto_complete_delay: float = 4.0
var auto_timer: float = 0.0

# --- Node References ---
@onready var rice_button: TextureButton = $RiceButton
@onready var spam_button: TextureButton = $SpamButton
@onready var nori_button: TextureButton = $NoriButton
@onready var assembly_plate: Sprite2D = $AssemblyPlate
@onready var step_indicator: Label = $StepIndicator
@onready var assembly_timer_bar: ProgressBar = $AssemblyTimerBar
@onready var feedback_label: Label = $FeedbackLabel

# --- Assembly Timer (gentle, not punishing) ---
@export var assembly_time_limit: float = 10.0
var assembly_time_left: float = 0.0

func _ready() -> void:
	reset_assembly()
	_connect_buttons()

func _connect_buttons() -> void:
	rice_button.pressed.connect(_on_rice_tapped)
	spam_button.pressed.connect(_on_spam_tapped)
	nori_button.pressed.connect(_on_nori_tapped)

func _process(delta: float) -> void:
	if not is_assembling:
		return

	# Update assembly timer (gentle - just resets, never punishes)
	assembly_time_left -= delta
	assembly_timer_bar.value = (assembly_time_left / assembly_time_limit) * 100.0

	if assembly_time_left <= 0:
		_gentle_timeout()

	# Auto-complete for very young kids
	if auto_complete_enabled and current_step != Step.RICE:
		auto_timer -= delta
		if auto_timer <= 0:
			_auto_complete_step()

# --- Ingredient Tap Handlers ---
func _on_rice_tapped() -> void:
	if current_step != Step.RICE:
		_wrong_step_feedback()
		return
	_advance_step(Step.SPAM, "Rice placed! 🍚")
	_animate_button(rice_button)
	_show_ingredient_on_plate("rice")

func _on_spam_tapped() -> void:
	if current_step != Step.SPAM:
		_wrong_step_feedback()
		return
	_advance_step(Step.NORI, "Spam grilled! 🥩")
	_animate_button(spam_button)
	_show_ingredient_on_plate("spam")

func _on_nori_tapped() -> void:
	if current_step != Step.NORI:
		_wrong_step_feedback()
		return
	_complete_assembly()
	_animate_button(nori_button)
	_show_ingredient_on_plate("nori")

func _advance_step(next_step: Step, message: String) -> void:
	current_step = next_step
	is_assembling = true
	assembly_time_left = assembly_time_limit
	auto_timer = auto_complete_delay
	_update_step_indicator()
	_show_feedback(message, Color.GREEN)
	_highlight_next_button()

func _complete_assembly() -> void:
	current_step = Step.COMPLETE
	is_assembling = false
	_show_feedback("Musubi ready! Throw it! 🎯", Color.YELLOW)

	# Sparkle/celebration animation
	_play_complete_animation()

	# Tell the game a musubi is ready to throw
	var spawn_pos := assembly_plate.global_position
	musubi_ready.emit(current_musubi_type, spawn_pos)
	GameManager.musubi_assembled.emit(current_musubi_type)

	# Auto-reset after a short delay
	await get_tree().create_timer(0.5).timeout
	reset_assembly()

# --- Visual Feedback ---
func _update_step_indicator() -> void:
	match current_step:
		Step.RICE:
			step_indicator.text = "Tap the RICE! 🍚"
		Step.SPAM:
			step_indicator.text = "Now the SPAM! 🥩"
		Step.NORI:
			step_indicator.text = "Wrap with NORI! 🌿"
		Step.COMPLETE:
			step_indicator.text = "THROW IT! 🎯"

func _highlight_next_button() -> void:
	# Pulse/glow the next button to tap
	rice_button.modulate = Color.WHITE
	spam_button.modulate = Color.WHITE
	nori_button.modulate = Color.WHITE

	match current_step:
		Step.RICE:
			_pulse_button(rice_button)
		Step.SPAM:
			_pulse_button(spam_button)
		Step.NORI:
			_pulse_button(nori_button)

func _pulse_button(button: TextureButton) -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(button, "modulate", Color(1.3, 1.3, 0.8), 0.4)
	tween.tween_property(button, "modulate", Color.WHITE, 0.4)

func _animate_button(button: TextureButton) -> void:
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.15)

func _show_ingredient_on_plate(ingredient: String) -> void:
	# Animate ingredient appearing on the assembly plate
	# In full game, this shows the musubi being built step by step
	pass

func _play_complete_animation() -> void:
	# Sparkles and celebration when musubi is complete
	var tween := create_tween()
	tween.tween_property(assembly_plate, "scale", Vector2(1.4, 1.4), 0.15)
	tween.tween_property(assembly_plate, "scale", Vector2(1.0, 1.0), 0.2)

func _show_feedback(text: String, color: Color) -> void:
	feedback_label.text = text
	feedback_label.modulate = color
	var tween := create_tween()
	tween.tween_property(feedback_label, "modulate:a", 1.0, 0.1)
	tween.tween_property(feedback_label, "modulate:a", 0.0, 1.5)

func _wrong_step_feedback() -> void:
	# Gentle "not yet" feedback - never punishing
	_show_feedback("Not yet! Check the order 😊", Color(1, 0.7, 0.3))
	# Wiggle the correct button to help the player
	_highlight_next_button()

func _gentle_timeout() -> void:
	# Timer ran out - just reset, no penalty, encouraging message
	_show_feedback("No worries! Let's try again! 💪", Color(0.5, 0.8, 1.0))
	reset_assembly()

func _auto_complete_step() -> void:
	# For very young kids: auto-advance after delay
	match current_step:
		Step.SPAM:
			_on_spam_tapped()
		Step.NORI:
			_on_nori_tapped()

# --- Reset ---
func reset_assembly() -> void:
	current_step = Step.RICE
	is_assembling = false
	assembly_time_left = assembly_time_limit
	assembly_timer_bar.value = 100.0
	_update_step_indicator()
	_highlight_next_button()
