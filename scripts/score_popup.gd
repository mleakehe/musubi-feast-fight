## ScorePopup - Floating score text that pops up on hits.
## "+100" with combo multiplier, floats up and fades out.
extends Label

var float_speed: float = 80.0
var lifetime: float = 1.2

func _ready() -> void:
	# Pop in animation
	scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
	tween.tween_interval(lifetime - 0.5)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

func _process(delta: float) -> void:
	position.y -= float_speed * delta
	# Gentle sway
	position.x += sin(Time.get_ticks_msec() * 0.01) * 0.5

static func create(parent: Node, pos: Vector2, points: int, combo: int) -> void:
	var popup := Label.new()
	popup.set_script(load("res://scripts/score_popup.gd"))
	popup.global_position = pos
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	if combo > 1:
		popup.text = "+" + str(points) + " x" + str(combo) + "!"
		popup.add_theme_font_size_override("font_size", 36)
		popup.modulate = Color(1, 0.9, 0.2)  # Gold for combos
	else:
		popup.text = "+" + str(points)
		popup.add_theme_font_size_override("font_size", 28)
		popup.modulate = Color.WHITE

	parent.add_child(popup)
