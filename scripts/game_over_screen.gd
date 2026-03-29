## GameOverScreen - Fun, encouraging end screen with stats and replay.
## Never feels like a "loss" — always positive and celebratory.
extends Control

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel
@onready var combo_label: Label = $VBoxContainer/ComboLabel
@onready var coins_label: Label = $VBoxContainer/CoinsLabel
@onready var message_label: Label = $VBoxContainer/MessageLabel
@onready var replay_button: Button = $VBoxContainer/ReplayButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

# --- Encouraging End Messages ---
const END_MESSAGES: Array[String] = [
	"Joshy Boy had so much fun! Play again?",
	"Amazing feast fight! You're a musubi master!",
	"Great job, keiki! Joshy Boy is impressed!",
	"What a feast fight! The best one yet!",
	"You showed Joshy Boy who's boss! 🌟",
]

func _ready() -> void:
	replay_button.pressed.connect(_on_replay)
	menu_button.pressed.connect(_on_menu)
	_show_results()

func _show_results() -> void:
	# Always positive title
	if GameManager.score >= GameManager.high_score and GameManager.score > 0:
		title_label.text = "NEW HIGH SCORE! 🌟"
		title_label.modulate = Color(1, 0.85, 0.2)
	else:
		title_label.text = "Great Feast Fight!"

	score_label.text = "Score: " + str(GameManager.score)
	high_score_label.text = "Best: " + str(GameManager.high_score)
	combo_label.text = "Best Combo: x" + str(GameManager.max_combo)
	coins_label.text = "Coins Earned: " + str(GameManager.total_coins_earned)
	message_label.text = END_MESSAGES[randi() % END_MESSAGES.size()]

	# Animate results appearing
	_animate_results()

func _animate_results() -> void:
	var nodes: Array[Control] = [
		title_label, score_label, high_score_label,
		combo_label, coins_label, message_label,
		replay_button, menu_button
	]
	for i in nodes.size():
		var node := nodes[i]
		node.modulate.a = 0
		var tween := create_tween()
		tween.tween_interval(0.15 * i)
		tween.tween_property(node, "modulate:a", 1.0, 0.3)

func _on_replay() -> void:
	GameManager.start_game(GameManager.is_endless_mode)
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")

func _on_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
