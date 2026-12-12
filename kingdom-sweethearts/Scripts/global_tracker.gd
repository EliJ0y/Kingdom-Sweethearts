extends Node

var new_game = true
var current_level = 1
var unread_scrolls = true

var levels = [preload("res://Resources/Levels/Level_1.tres"), 
			  preload("res://Resources/Levels/Level_2.tres"),
			  preload("res://Resources/Levels/Level_3.tres")]

var player_inventory = preload("res://Resources/Player_Inventory.tres")
var total_coins = 0
var scroll_count = 0

var gazebo_first_visit = true

var is_scrolls_open = false

var date_tiers: Array[int] = [-1, -1]

var rose_colours: Array[ShopsResource] = []

var book_objective_marker_shown = false

func _ready() -> void:
	var roses = preload("res://Resources/Florist/Roses.tres")
	for i in range(roses.flower_colours.size()):
		var colour: ShopsResource = roses.duplicate()
		colour.colour_index = i
		rose_colours.append(colour)

func update_inventory_item_count(item: ShopsResource, number_of_items: int):
	print(item)
	print(player_inventory.inventory)
	if player_inventory.inventory.has(item):
		print("has")
		var item_slot = player_inventory.inventory.find(item)
		player_inventory.item_count[item_slot] += number_of_items
	else:
		player_inventory.item_count.append(number_of_items)
		player_inventory.inventory.append(item)

func get_current_level() -> LevelsResource:
	return levels[current_level - 1]

func next_level():
	if current_level < levels.size():
		current_level += 1
		scroll_count = 0
		unread_scrolls = true

func is_last_level():
	return current_level >= levels.size()

func reset_date_tiers():
	date_tiers = [-1, -1]

func record_gift_tier(character_index: int, tier: int):
	if character_index >= 0 and character_index < date_tiers.size():
		date_tiers[character_index] = tier

func increment_gift_tier(character_index: int):
	if character_index >= 0 and character_index < date_tiers.size():
		date_tiers[character_index] = min(date_tiers[character_index] + 1, 3)

func get_date_ending() -> String:
	var total = date_tiers[0] + date_tiers[1]
	if total <= 1:
		return "hate_ending"
	elif total > 1 and total <= 3:
		return "friendship_ending"
	else:
		return "love_ending"

func reset_game():
	new_game = true
	current_level = 1
	unread_scrolls = true
	total_coins = 0
	scroll_count = 0
	gazebo_first_visit = true
	is_scrolls_open = false
	reset_date_tiers()


#minigames code
#bouquet making minigame
func get_stalks_in_bouquet() -> Array[ShopsResource]:
	var stalks: Array[ShopsResource]
	for i in player_inventory.inventory.size():
		var item = player_inventory.inventory[i]
		if item.item_type == ShopsResource.ItemType.Flowers:
			for stalk in player_inventory.item_count[i]:
				stalks.append(item)
	return stalks

func get_flower_texture(item: ShopsResource) -> Texture2D:
	if item.flower_textures.is_empty():
		return item.texture
	else:
		return item.flower_textures[item.colour_index]

func remove_stalks(item: ShopsResource, amount: int):
	var index = player_inventory.inventory.find(item)
	if index == -1:
		return
	player_inventory.item_count[index] -= amount
	if player_inventory.item_count[index] <= 0:
		player_inventory.inventory.remove_at(index)
		player_inventory.item_count.remove_at(index)
