## JoshyBoy - The lovable goof uncle who sneaks in to steal ingredients.
## Never gets hurt — reacts with hilarious, over-the-top silly animations.
## Big-headed, goofy "Bully Head" cartoon character.
extends CharacterBody2D

signal got_hit(reaction_type: String)
signal stole_ingredient()
signal surrendered()

# --- Joshy Boy Properties ---
@export var move_speed: float = 120.0
@export var sneak_speed: float = 60.0
@export var health_points: int = 3  # Hits before he retreats (not hurt, just gives up)

# --- State Machine ---
enum State { SNEAKING, STEALING, HIT_REACTION, RETREATING, SURRENDERING, IDLE, ENTERING }
var current_state: State = State.IDLE

# --- Visual Nodes ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var speech_bubble: Label = $SpeechBubble
@onready var hit_particles: GPUParticles2D = $HitParticles
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# --- Movement ---
var target_position: Vector2 = Vector2.ZERO
var entry_side: String = "left"  # "left", "right", "top"
var hits_taken: int = 0
var is_active: bool = false

# --- Silly Quotes ---
const HIT_QUOTES: Array[String] = [
	"Oof! Good one, kiddo!",
	"Joshy Boy got musubied again!",
	"Ahh! That was a good one!",
	"Hey! My shirt! Haha!",
	"Whoa! Nice arm!",
	"Okay okay, you win this round!",
	"Mmm... actually that's tasty!",
	"Bully Head defeated! Haha!",
]

const SNEAK_QUOTES: Array[String] = [
	"Hehe... musubi time...",
	"Joshy Boy is hungry...",
	"Nobody will notice...",
	"Just one little bite...",
	"Shhh... sneaky sneaky...",
]

const SURRENDER_QUOTES: Array[String] = [
	"Okay! I give up! You're too good!",
	"I'll bring MORE ingredients! Haha!",
	"Joshy Boy surrenders! 👍",
	"You win, keiki! Great job!",
	"I'll be back... with snacks!",
]

func _ready() -> void:
	add_to_group("joshy_boy")
	speech_bubble.visible = false

func _physics_process(delta: float) -> void:
	match current_state:
		State.SNEAKING:
			_process_sneaking(delta)
		State.STEALING:
			_process_stealing(delta)
		State.RETREATING:
			_process_retreating(delta)
		State.ENTERING:
			_process_entering(delta)

# --- State Behaviors ---
func _process_sneaking(delta: float) -> void:
	var direction := (target_position - global_position).normalized()
	velocity = direction * sneak_speed
	move_and_slide()

	# Silly bobbing animation while sneaking
	sprite.position.y = sin(Time.get_ticks_msec() * 0.005) * 5.0

	# Check if reached target (kitchen counter)
	if global_position.distance_to(target_position) < 30:
		start_stealing()

func _process_stealing(delta: float) -> void:
	# Grabby hands animation
	sprite.position.x = sin(Time.get_ticks_msec() * 0.01) * 3.0

func _process_entering(delta: float) -> void:
	var direction := (target_position - global_position).normalized()
	velocity = direction * move_speed
	move_and_slide()

	if global_position.distance_to(target_position) < 50:
		current_state = State.SNEAKING

func _process_retreating(delta: float) -> void:
	# Run away off-screen
	var exit_direction: Vector2
	match entry_side:
		"left":
			exit_direction = Vector2.LEFT
		"right":
			exit_direction = Vector2.RIGHT
		_:
			exit_direction = Vector2.UP

	velocity = exit_direction * move_speed * 1.5
	move_and_slide()

	# Remove when off-screen
	if global_position.x < -200 or global_position.x > 920 or global_position.y < -200:
		queue_free()

# --- Actions ---
func enter_scene(from_side: String, kitchen_target: Vector2) -> void:
	entry_side = from_side
	target_position = kitchen_target
	is_active = true
	current_state = State.ENTERING

	# Set starting position based on entry side
	match from_side:
		"left":
			global_position = Vector2(-100, kitchen_target.y - 50)
			sprite.flip_h = false
		"right":
			global_position = Vector2(820, kitchen_target.y - 50)
			sprite.flip_h = true
		"top":
			global_position = Vector2(kitchen_target.x, -100)

	# Show sneak quote
	_show_speech(SNEAK_QUOTES[randi() % SNEAK_QUOTES.size()], 2.0)
	visible = true

func start_stealing() -> void:
	current_state = State.STEALING
	# After a delay, steal an ingredient
	await get_tree().create_timer(2.0).timeout
	if current_state == State.STEALING:
		stole_ingredient.emit()
		_show_speech("Yoink! Hehe!", 1.5)
		retreat()

func take_hit() -> void:
	if current_state == State.HIT_REACTION:
		return  # Already reacting

	hits_taken += 1
	current_state = State.HIT_REACTION

	# Pick a random silly reaction
	var reaction := _pick_reaction()
	_play_reaction(reaction)

	# Show hit quote
	_show_speech(HIT_QUOTES[randi() % HIT_QUOTES.size()], 2.0)

	# Particle effects
	if hit_particles:
		hit_particles.emitting = true

	got_hit.emit(reaction)

	# After reaction, either continue or retreat
	await get_tree().create_timer(1.5).timeout

	if hits_taken >= health_points:
		surrender()
	else:
		current_state = State.SNEAKING

func surrender() -> void:
	current_state = State.SURRENDERING
	_show_speech(SURRENDER_QUOTES[randi() % SURRENDER_QUOTES.size()], 2.5)
	_play_surrender_animation()
	surrendered.emit()

	await get_tree().create_timer(2.5).timeout
	retreat()

func retreat() -> void:
	current_state = State.RETREATING
	_show_speech("I'll be back!", 1.0)

# --- Silly Reactions (the heart of the fun!) ---
func _pick_reaction() -> String:
	var reactions := ["dramatic_flop", "spin", "puffed_cheeks", "laugh", "knockback"]
	return reactions[randi() % reactions.size()]

func _play_reaction(reaction: String) -> void:
	match reaction:
		"dramatic_flop":
			_reaction_dramatic_flop()
		"spin":
			_reaction_spin()
		"puffed_cheeks":
			_reaction_puffed_cheeks()
		"laugh":
			_reaction_laugh()
		"knockback":
			_reaction_knockback()

func _reaction_dramatic_flop() -> void:
	# Over-the-top dramatic fall
	var tween := create_tween()
	tween.tween_property(sprite, "rotation_degrees", -90, 0.3).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "position:y", sprite.position.y + 30, 0.2)
	tween.tween_interval(0.5)
	tween.tween_property(sprite, "rotation_degrees", 0, 0.3)
	tween.tween_property(sprite, "position:y", 0, 0.2)

func _reaction_spin() -> void:
	# Spinning in circles
	var tween := create_tween()
	tween.tween_property(sprite, "rotation_degrees", 720, 0.6).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sprite, "rotation_degrees", 0, 0.1)

func _reaction_puffed_cheeks() -> void:
	# Scale up face (puffed cheeks effect)
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.5, 1.5), 0.15)
	tween.tween_interval(0.4)
	tween.tween_property(sprite, "scale", Vector2(0.8, 0.8), 0.1)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.15)

func _reaction_laugh() -> void:
	# Shaking with laughter
	var tween := create_tween().set_loops(4)
	tween.tween_property(sprite, "position:x", sprite.position.x + 5, 0.05)
	tween.tween_property(sprite, "position:x", sprite.position.x - 5, 0.05)
	tween.tween_property(sprite, "position:x", 0, 0.05)

func _reaction_knockback() -> void:
	# Pretend knocked back
	var knockback_dir := -1.0 if entry_side == "left" else 1.0
	var tween := create_tween()
	tween.tween_property(self, "position:x", position.x + (80 * knockback_dir), 0.2)
	tween.tween_property(self, "position:x", position.x + (40 * knockback_dir), 0.3)

func _play_surrender_animation() -> void:
	# Big thumbs up animation
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.3, 1.3), 0.2)
	tween.tween_property(sprite, "modulate", Color(1, 1, 0.7), 0.2)  # Golden glow
	tween.tween_interval(1.0)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.2)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.2)

# --- Speech Bubble ---
func _show_speech(text: String, duration: float) -> void:
	speech_bubble.text = text
	speech_bubble.visible = true
	var tween := create_tween()
	tween.tween_interval(duration)
	tween.tween_callback(func(): speech_bubble.visible = false)
