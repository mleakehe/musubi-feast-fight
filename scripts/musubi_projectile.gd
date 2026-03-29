## MusubiProjectile - The thrown musubi with arc physics.
## Simple, satisfying throw with trail particles and splat on impact.
extends RigidBody2D

signal hit_joshy(impact_position: Vector2)
signal missed()

# --- Musubi Properties ---
@export var musubi_type: String = "classic"
@export var throw_speed: float = 800.0
@export var arc_gravity: float = 400.0
@export var spin_speed: float = 720.0  # Degrees per second

# --- Visual Nodes ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var trail_particles: GPUParticles2D = $TrailParticles
@onready var splat_particles: GPUParticles2D = $SplatParticles
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var is_thrown: bool = false
var velocity_vec: Vector2 = Vector2.ZERO
var has_hit: bool = false

func _ready() -> void:
	# Start invisible until thrown
	gravity_scale = 0
	_set_musubi_visuals()

func _physics_process(delta: float) -> void:
	if not is_thrown or has_hit:
		return

	# Spin the musubi as it flies (fun visual)
	sprite.rotation_degrees += spin_speed * delta

	# Check if off-screen (missed)
	if global_position.y < -100 or global_position.x < -100 or global_position.x > 820:
		_on_missed()

# --- Throwing ---
func throw_toward(target_position: Vector2, from_position: Vector2) -> void:
	global_position = from_position
	is_thrown = true
	visible = true
	gravity_scale = 1.0

	# Calculate throw direction with arc
	var direction := (target_position - from_position).normalized()
	var distance := from_position.distance_to(target_position)

	# Add upward arc for satisfying throw feel
	var throw_velocity := direction * throw_speed
	throw_velocity.y -= distance * 0.3  # Arc upward based on distance

	linear_velocity = throw_velocity

	# Enable trail particles
	if trail_particles:
		trail_particles.emitting = true

	GameManager.musubis_thrown += 1

# --- Simple swipe-based throw (for touch input) ---
func throw_from_swipe(start_pos: Vector2, end_pos: Vector2) -> void:
	global_position = start_pos
	is_thrown = true
	visible = true
	gravity_scale = 1.0

	# Direction and power from swipe
	var swipe_vector := end_pos - start_pos
	var power := clampf(swipe_vector.length() / 200.0, 0.5, 2.0)

	# Throw upward and in swipe direction
	var throw_velocity := Vector2(swipe_vector.x * 2.0, -throw_speed) * power
	linear_velocity = throw_velocity

	if trail_particles:
		trail_particles.emitting = true

	GameManager.musubis_thrown += 1

# --- Collision ---
func _on_body_entered(body: Node2D) -> void:
	if has_hit:
		return

	if body.is_in_group("joshy_boy"):
		_on_hit_joshy(body)
	elif body.is_in_group("ground"):
		_on_missed()

func _on_hit_joshy(joshy: Node2D) -> void:
	has_hit = true
	is_thrown = false
	linear_velocity = Vector2.ZERO
	gravity_scale = 0

	# Stop trail, start splat
	if trail_particles:
		trail_particles.emitting = false
	if splat_particles:
		splat_particles.emitting = true

	# Satisfying hit animation
	_play_hit_animation()

	hit_joshy.emit(global_position)
	GameManager.add_hit()

	# Clean up after particles finish
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _on_missed() -> void:
	has_hit = true
	is_thrown = false
	missed.emit()

	# Gentle bounce animation before disappearing
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)

# --- Visuals ---
func _set_musubi_visuals() -> void:
	# Set sprite/color based on musubi type
	match musubi_type:
		"classic":
			sprite.modulate = Color(1, 1, 1)  # White rice, dark nori
		"teriyaki":
			sprite.modulate = Color(1, 0.85, 0.6)  # Golden
		"pineapple":
			sprite.modulate = Color(1, 0.95, 0.4)  # Yellow
		"spicy":
			sprite.modulate = Color(1, 0.5, 0.3)  # Red-orange

func _play_hit_animation() -> void:
	# Squash and pop
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.8, 0.4), 0.08)
	tween.tween_property(sprite, "scale", Vector2(0.6, 1.4), 0.08)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.1)
