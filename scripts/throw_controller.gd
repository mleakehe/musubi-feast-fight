## ThrowController - Handles swipe/tap input to throw musubis at Joshy Boy.
## Optimized for little fingers: big targets, forgiving direction detection.
extends Node2D

signal throw_started(direction: Vector2)
signal throw_completed(hit: bool)

# --- Configuration ---
@export var musubi_scene: PackedScene
@export var throw_origin: Vector2 = Vector2(360, 900)  # Bottom center of screen
@export var min_swipe_distance: float = 30.0  # Very short swipe works (forgiving)
@export var aim_assist_strength: float = 0.4  # Auto-correct toward nearest Joshy

# --- Touch State ---
var is_touching: bool = false
var touch_start: Vector2 = Vector2.ZERO
var touch_current: Vector2 = Vector2.ZERO
var has_musubi_ready: bool = false

# --- Aim Assist ---
var aim_line: Line2D
var aim_dots: Array[Sprite2D] = []

func _ready() -> void:
	# Create aim line for visual feedback
	aim_line = Line2D.new()
	aim_line.width = 4.0
	aim_line.default_color = Color(1, 1, 1, 0.4)
	add_child(aim_line)

func _input(event: InputEvent) -> void:
	if not has_musubi_ready:
		return

	# Handle touch/mouse input
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		var pos := _get_event_position(event)
		var pressed := _is_pressed(event)

		if pressed:
			_start_touch(pos)
		else:
			_end_touch(pos)

	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and is_touching):
		var pos := _get_event_position(event)
		_update_touch(pos)

func _start_touch(pos: Vector2) -> void:
	# Only start throw from bottom portion of screen (kitchen area)
	if pos.y < 600:
		# Tap directly on Joshy Boy = quick throw at him
		_quick_throw_at_position(pos)
		return

	is_touching = true
	touch_start = pos
	touch_current = pos
	aim_line.visible = true

func _update_touch(pos: Vector2) -> void:
	if not is_touching:
		return
	touch_current = pos
	_update_aim_line()

func _end_touch(pos: Vector2) -> void:
	if not is_touching:
		return

	is_touching = false
	aim_line.visible = false
	aim_line.clear_points()

	var swipe_vector := touch_start - pos  # Reversed: swipe up = throw up
	var distance := swipe_vector.length()

	if distance < min_swipe_distance:
		# Very short swipe = throw straight up (forgiving!)
		_throw_musubi(Vector2(0, -1))
	else:
		var direction := swipe_vector.normalized()
		# Apply aim assist
		direction = _apply_aim_assist(direction, touch_start)
		_throw_musubi(direction)

# --- Quick Throw (tap on Joshy Boy) ---
func _quick_throw_at_position(target_pos: Vector2) -> void:
	if not has_musubi_ready:
		return

	var musubi := _create_musubi()
	if musubi:
		musubi.throw_toward(target_pos, throw_origin)
		has_musubi_ready = false
		throw_started.emit((target_pos - throw_origin).normalized())

# --- Swipe Throw ---
func _throw_musubi(direction: Vector2) -> void:
	if not has_musubi_ready:
		return

	var musubi := _create_musubi()
	if musubi:
		var target := throw_origin + direction * 600
		musubi.throw_toward(target, throw_origin)
		has_musubi_ready = false
		throw_started.emit(direction)

func _create_musubi() -> Node2D:
	if not musubi_scene:
		push_warning("Musubi scene not assigned to ThrowController!")
		return null

	var musubi: RigidBody2D = musubi_scene.instantiate()
	get_tree().current_scene.add_child(musubi)

	# Connect signals
	musubi.hit_joshy.connect(_on_musubi_hit)
	musubi.missed.connect(_on_musubi_missed)

	return musubi

# --- Aim Assist (helps little kids hit Joshy Boy) ---
func _apply_aim_assist(direction: Vector2, from_pos: Vector2) -> Vector2:
	# Find nearest Joshy Boy
	var joshys := get_tree().get_nodes_in_group("joshy_boy")
	if joshys.is_empty():
		return direction

	var nearest_joshy: Node2D = null
	var nearest_dist := INF

	for joshy in joshys:
		if not is_instance_valid(joshy):
			continue
		var dist := from_pos.distance_to(joshy.global_position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest_joshy = joshy

	if nearest_joshy:
		var to_joshy := (nearest_joshy.global_position - from_pos).normalized()
		# Blend between player's aim and perfect aim
		direction = direction.lerp(to_joshy, aim_assist_strength)
		direction = direction.normalized()

	return direction

# --- Aim Line Visual ---
func _update_aim_line() -> void:
	aim_line.clear_points()
	var swipe_vector := touch_start - touch_current
	if swipe_vector.length() < 10:
		return

	var direction := swipe_vector.normalized()
	var num_dots := 5
	for i in num_dots:
		var t := float(i) / num_dots
		var point := throw_origin + direction * (t * 300)
		# Add arc
		point.y -= sin(t * PI) * 80
		aim_line.add_point(point)

# --- Callbacks ---
func _on_musubi_hit(impact_pos: Vector2) -> void:
	throw_completed.emit(true)

func _on_musubi_missed() -> void:
	throw_completed.emit(false)

func set_musubi_ready(ready: bool) -> void:
	has_musubi_ready = ready

# --- Input Helpers ---
func _get_event_position(event: InputEvent) -> Vector2:
	if event is InputEventScreenTouch:
		return event.position
	elif event is InputEventScreenDrag:
		return event.position
	elif event is InputEventMouseButton:
		return event.position
	elif event is InputEventMouseMotion:
		return event.position
	return Vector2.ZERO

func _is_pressed(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return event.pressed
	elif event is InputEventMouseButton:
		return event.pressed
	return false
