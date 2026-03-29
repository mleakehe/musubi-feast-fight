## MainMenu - Cheerful main menu with big, kid-friendly buttons.
## Hawaiian picnic vibes with bouncing animations.
extends Control

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var endless_button: Button = $VBoxContainer/EndlessButton
@onready var shop_button: Button = $VBoxContainer/ShopButton
@onready var high_score_label: Label = $VBoxContainer/HighScoreLabel

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	endless_button.pressed.connect(_on_endless_pressed)
	shop_button.pressed.connect(_on_shop_pressed)

	# Show high score
	high_score_label.text = "Best: " + str(GameManager.high_score)

	# Bouncy title animation
	_animate_title()
	_animate_buttons()

func _animate_title() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(title_label, "position:y", title_label.position.y - 10, 0.8).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(title_label, "position:y", title_label.position.y + 10, 0.8).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)

func _animate_buttons() -> void:
	# Staggered bounce-in for buttons
	var buttons: Array[Control] = [play_button, endless_button, shop_button]
	for i in buttons.size():
		var btn := buttons[i]
		btn.scale = Vector2.ZERO
		var tween := create_tween()
		tween.tween_interval(0.2 * i)
		tween.tween_property(btn, "scale", Vector2(1.1, 1.1), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)

func _on_play_pressed() -> void:
	GameManager.start_game(false)
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")

func _on_endless_pressed() -> void:
	GameManager.start_game(true)
	get_tree().change_scene_to_file("res://scenes/gameplay.tscn")

func _on_shop_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/shop.tscn")
