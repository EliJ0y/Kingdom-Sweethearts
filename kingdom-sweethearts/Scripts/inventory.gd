extends Control

signal items_confirmed(items: Dictionary)

@onready var player_inventory = preload("res://Resources/Player_Inventory.tres")
@onready var slots_list = $NinePatchRect/GridContainer.get_children()

var handing_items_over = false;
var selected_items: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(slots_list.size()):
		slots_list[i].item_pressed.connect(on_slot_item_pressed.bind(i)) #signal from inventory_slot script
		slots_list[i].amount_changed.connect(on_slot_amount_changed.bind(i))

func update_slots(): 
	for i in range(slots_list.size()):
		if i < player_inventory.inventory.size():
			slots_list[i].update_item(player_inventory.inventory[i], player_inventory.item_count[i])
		else:
			slots_list[i].update_item(null, 0)

func on_slot_item_pressed(item: ShopsResource, slot_index):
	if item == null or !handing_items_over:
		return
	if selected_items.has(slot_index):
		selected_items.erase(slot_index)
		slots_list[slot_index].hide_amount_picker()
	else:
		selected_items[slot_index] = 1
		var count = player_inventory.item_count[slot_index]
		if count > 1:
			slots_list[slot_index].show_amount_picker(count)
	refresh_highlights()

func refresh_highlights():
	for i in range(slots_list.size()):
		slots_list[i].set_highlight(selected_items.has(i))

func take_selected_items() -> Dictionary:
	var chosen_items: Dictionary = {}
	for index in selected_items:
		chosen_items[player_inventory.inventory[index]] = selected_items[index]
	return chosen_items

func remove_selected_items():
	var indices = selected_items.keys()
	indices.sort()
	indices.reverse()
	for index in indices:
		player_inventory.item_count[index] -= selected_items[index]
		if player_inventory.item_count[index] <= 0:
			player_inventory.inventory.remove_at(index)
			player_inventory.item_count.remove_at(index)

func confirm_selection():
	var confirmed_items = take_selected_items()
	remove_selected_items()
	selected_items.clear()
	update_slots()
	refresh_highlights()
	items_confirmed.emit(confirmed_items)

func on_slot_amount_changed(value: int, slot_index: int):
	if selected_items.has(slot_index):
		selected_items[slot_index] = value
