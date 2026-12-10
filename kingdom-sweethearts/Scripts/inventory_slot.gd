extends Panel

signal item_pressed(item: ShopsResource)
signal amount_changed(value: int)

@onready var player_inventory = preload("res://Resources/Player_Inventory.tres")
@onready var slot_sprite: Sprite2D = $Slot
@onready var item_display: Sprite2D = $"CenterContainer/Panel/Item Display"
@onready var amount: Label = $CenterContainer/Panel/Amount
@onready var amount_picker: SpinBox = $"CenterContainer/Panel/Amount Picker"

var current_item: ShopsResource = null

func update_item(item: ShopsResource, number_of_items: int):
	current_item = item
	hide_amount_picker()
	
	if !item:
		item_display.visible = false
		amount.text = ""
	elif number_of_items == 0:
		item_display.texture = null
		amount.text = ""
	else:
		item_display.visible = true
		if item.flower_textures.is_empty():
			item_display.texture = item.texture
			amount.text = "x" + str(number_of_items)
		else:
			item_display.texture = item.flower_textures[item.colour_index]
			amount.text = "x" + str(number_of_items)

func set_highlight(is_highlighted: bool):
	if is_highlighted:
		slot_sprite.self_modulate = Color(1.0, 0.85, 0.3)
	else:
		slot_sprite.self_modulate = Color(1.0, 1.0, 1.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if current_item != null:
					item_pressed.emit(current_item)

func show_amount_picker(total_amount: int):
	amount.hide()
	amount_picker.max_value = total_amount
	amount_picker.value = 1
	amount_picker.show()

func hide_amount_picker():
	amount.show()
	amount_picker.hide()

func _on_amount_picker_value_changed(value: float) -> void:
	amount_changed.emit(value)
