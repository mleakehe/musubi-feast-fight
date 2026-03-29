## Shop - Unlock new musubi types, Joshy Boy costumes, and kid avatars.
## Uses Musubi Coins earned from gameplay.
extends Control

@onready var coins_label: Label = $TopBar/CoinsLabel
@onready var back_button: Button = $TopBar/BackButton
@onready var items_container: VBoxContainer = $ScrollContainer/ItemsContainer

# --- Shop Items ---
var shop_items: Array[Dictionary] = [
	{"id": "teriyaki", "name": "Teriyaki Musubi", "cost": 50, "type": "musubi",
	 "description": "Sticky and sweet! Slows Joshy Boy down."},
	{"id": "pineapple", "name": "Pineapple Musubi", "cost": 100, "type": "musubi",
	 "description": "Juicy splat effect! Extra funny."},
	{"id": "spicy", "name": "Spicy Musubi", "cost": 150, "type": "musubi",
	 "description": "So fast! Joshy Boy can't dodge it."},
	{"id": "chef_hat", "name": "Chef Joshy", "cost": 75, "type": "costume",
	 "description": "Joshy Boy in a chef hat. Extra silly!"},
	{"id": "beach_clothes", "name": "Beach Joshy", "cost": 100, "type": "costume",
	 "description": "Aloha shirt Joshy Boy. Mahalo!"},
	{"id": "superhero_cape", "name": "Super Joshy", "cost": 200, "type": "costume",
	 "description": "Cape-wearing Joshy Boy. Still can't dodge musubi!"},
	{"id": "keiki_hula", "name": "Hula Keiki", "cost": 125, "type": "kid",
	 "description": "Keiki avatar with a flower lei!"},
]

func _ready() -> void:
	back_button.pressed.connect(_on_back)
	_update_coins()
	_populate_shop()

func _update_coins() -> void:
	coins_label.text = str(GameManager.coins) + " Musubi Coins"

func _populate_shop() -> void:
	for item in shop_items:
		var item_panel := _create_item_panel(item)
		items_container.add_child(item_panel)

func _create_item_panel(item: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(650, 120)

	var hbox := HBoxContainer.new()
	panel.add_child(hbox)

	# Item info
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label := Label.new()
	name_label.text = item["name"]
	name_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(name_label)

	var desc_label := Label.new()
	desc_label.text = item["description"]
	desc_label.add_theme_font_size_override("font_size", 16)
	desc_label.modulate = Color(0.7, 0.7, 0.7)
	vbox.add_child(desc_label)

	hbox.add_child(vbox)

	# Buy/Owned button
	var buy_btn := Button.new()
	buy_btn.custom_minimum_size = Vector2(120, 60)

	var is_owned := _is_item_owned(item)
	if is_owned:
		buy_btn.text = "Owned!"
		buy_btn.disabled = true
	else:
		buy_btn.text = str(item["cost"]) + " coins"
		buy_btn.disabled = GameManager.coins < item["cost"]
		buy_btn.pressed.connect(_buy_item.bind(item, buy_btn))

	hbox.add_child(buy_btn)

	return panel

func _is_item_owned(item: Dictionary) -> bool:
	match item["type"]:
		"musubi":
			return item["id"] in GameManager.unlocked_musubis
		"costume":
			return item["id"] in GameManager.unlocked_costumes
		"kid":
			return item["id"] in GameManager.unlocked_kids
	return false

func _buy_item(item: Dictionary, button: Button) -> void:
	if GameManager.coins < item["cost"]:
		return

	GameManager.coins -= item["cost"]

	match item["type"]:
		"musubi":
			GameManager.unlocked_musubis.append(item["id"])
		"costume":
			GameManager.unlocked_costumes.append(item["id"])
		"kid":
			GameManager.unlocked_kids.append(item["id"])

	GameManager.save_data()
	button.text = "Owned!"
	button.disabled = true
	_update_coins()

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
