## GameManager - Global singleton managing score, coins, combos, and game state.
## Autoloaded as "GameManager" so any script can access it.
extends Node

# --- Signals ---
signal score_changed(new_score: int)
signal combo_changed(new_combo: int)
signal coins_changed(new_coins: int)
signal joshy_hit(hit_position: Vector2)
signal musubi_assembled(musubi_type: String)
signal game_over()
signal wave_complete(wave_number: int)

# --- Game State ---
var score: int = 0
var high_score: int = 0
var combo: int = 0
var max_combo: int = 0
var coins: int = 0
var total_coins_earned: int = 0
var current_wave: int = 1
var joshy_hits: int = 0
var musubis_thrown: int = 0
var is_playing: bool = false
var is_endless_mode: bool = false

# --- Combo Timing ---
var combo_timer: float = 0.0
const COMBO_WINDOW: float = 3.0  # Seconds to keep combo alive

# --- Unlockables ---
var unlocked_musubis: Array[String] = ["classic"]
var unlocked_costumes: Array[String] = ["default"]
var unlocked_kids: Array[String] = ["keiki_default"]

# --- Encouraging Messages ---
const HIT_MESSAGES: Array[String] = [
	"Yay! You got Joshy Boy!",
	"Great throw!",
	"Super musubi attack!",
	"Joshy Boy got musubied!",
	"Amazing aim!",
	"Wow, nice one!",
	"Aloha power!",
	"Musubi master!",
]

const MISS_MESSAGES: Array[String] = [
	"Almost! Try again!",
	"So close! You got this!",
	"Keep trying, keiki!",
	"Joshy Boy got lucky!",
]

const COMBO_MESSAGES: Dictionary = {
	3: "Triple combo! 🌟",
	5: "AMAZING combo! ⭐⭐",
	10: "MUSUBI MASTER!! 🌟⭐🌟",
}

func _ready() -> void:
	load_save_data()

func _process(delta: float) -> void:
	if combo > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			reset_combo()

# --- Score Management ---
func add_score(points: int) -> void:
	var multiplier := 1 + (combo * 0.25)
	var final_points := int(points * multiplier)
	score += final_points
	if score > high_score:
		high_score = score
	score_changed.emit(score)

func add_hit() -> void:
	joshy_hits += 1
	combo += 1
	combo_timer = COMBO_WINDOW
	if combo > max_combo:
		max_combo = combo
	combo_changed.emit(combo)

	# Bonus coins for combos
	if combo >= 3:
		add_coins(combo)

	add_score(100)

func add_coins(amount: int) -> void:
	coins += amount
	total_coins_earned += amount
	coins_changed.emit(coins)

func reset_combo() -> void:
	combo = 0
	combo_changed.emit(combo)

func get_hit_message() -> String:
	return HIT_MESSAGES[randi() % HIT_MESSAGES.size()]

func get_miss_message() -> String:
	return MISS_MESSAGES[randi() % MISS_MESSAGES.size()]

func get_combo_message() -> String:
	for threshold in COMBO_MESSAGES.keys():
		if combo == threshold:
			return COMBO_MESSAGES[threshold]
	return ""

# --- Game Flow ---
func start_game(endless: bool = false) -> void:
	score = 0
	combo = 0
	max_combo = 0
	current_wave = 1
	joshy_hits = 0
	musubis_thrown = 0
	is_playing = true
	is_endless_mode = endless
	score_changed.emit(score)
	combo_changed.emit(combo)

func end_game() -> void:
	is_playing = false
	save_data()
	game_over.emit()

func advance_wave() -> void:
	current_wave += 1
	add_coins(10 * current_wave)
	wave_complete.emit(current_wave)

# --- Persistence (auto-save) ---
func save_data() -> void:
	var save_dict := {
		"high_score": high_score,
		"coins": coins,
		"total_coins_earned": total_coins_earned,
		"unlocked_musubis": unlocked_musubis,
		"unlocked_costumes": unlocked_costumes,
		"unlocked_kids": unlocked_kids,
	}
	var file := FileAccess.open("user://save_data.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict))

func load_save_data() -> void:
	if not FileAccess.file_exists("user://save_data.json"):
		return
	var file := FileAccess.open("user://save_data.json", FileAccess.READ)
	if not file:
		return
	var data = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		high_score = data.get("high_score", 0)
		coins = data.get("coins", 0)
		total_coins_earned = data.get("total_coins_earned", 0)
		if data.has("unlocked_musubis"):
			unlocked_musubis.assign(data["unlocked_musubis"])
		if data.has("unlocked_costumes"):
			unlocked_costumes.assign(data["unlocked_costumes"])
		if data.has("unlocked_kids"):
			unlocked_kids.assign(data["unlocked_kids"])
