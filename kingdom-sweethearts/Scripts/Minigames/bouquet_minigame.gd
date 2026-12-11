extends Node2D

signal finished_arranging

@onready var home_desk_area: Rect2 = $"Home Desk Area".get_rect()
@onready var paper_area: Rect2 = $"Paper Area".get_rect()
@onready var placement_area: Rect2 = $"Placement Area".get_rect()
@onready var stalks_holder: Node2D = $"Stalks Holder"

var individual_stalk_scene = preload("res://Scenes/Minigames/bouquet_stalk.tscn")

var dragged_stalk: Sprite2D = null
var drag_offset: Vector2 = Vector2.ZERO

func start():
	show()
	for child in stalks_holder.get_children():
		child. queue_free()
	
	for item in GlobalTracker.get_stalks_in_bouquet():
		var stalk = individual_stalk_scene.instantiate()
		stalk.item = item
		stalk.texture = GlobalTracker.get_flower_texture(item)
		stalk.position = Vector2(randf_range(placement_area.position.x, placement_area.end.x),
								 randf_range(placement_area.position.y, placement_area.end.y))
		stalk.rotation_degrees = randf_range(-20, 20)
		stalks_holder.add_child(stalk)

func _unhandled_input(event: InputEvent) -> void:
	if !visible:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			pick_stalk()
		else:
			drop_stalk()
	elif event is InputEventMouseMotion and dragged_stalk:
		var target = get_local_mouse_position() + drag_offset
		dragged_stalk.position = target.clamp(home_desk_area.position, home_desk_area.end)

func pick_stalk():
	var stalks = stalks_holder.get_children()
	stalks.reverse()
	for stalk in stalks:
		var local = stalk.to_local(get_global_mouse_position())
		if stalk.get_rect().has_point(local) and stalk.is_pixel_opaque(local):
			dragged_stalk = stalk
			drag_offset = stalk.position - get_local_mouse_position()
			#bring the stalk being moved to the front
			stalks_holder.move_child(stalk, -1)
			return

func drop_stalk():
	if dragged_stalk == null:
		return
	if paper_area.has_point(dragged_stalk.position) and !placement_area.has_point(dragged_stalk.position):
		dragged_stalk.position = dragged_stalk.position.clamp(placement_area.position, placement_area.end)
	dragged_stalk = null

func wrap_bouquet():
	var stored_data: Array[Dictionary]
	var used_counts: Dictionary
	var positions: Array[Vector2]
	
	for stalk in stalks_holder.get_children():
		if placement_area.has_point(stalk.position):
			stored_data.append({
				"flower": stalk.item,
				"position": stalk.position,
				"rotation": stalk.rotation,
				"flipped": stalk.flip_h
			})
			used_counts[stalk.item] = used_counts.get(stalk.item, 0) + 1
			positions.append(stalk.position)
	
	#so the stalks' positions in the placement area translate to being in the bouquet
	if !positions.is_empty():
		var centre = Vector2.ZERO
		for pos in positions:
			centre += pos
		centre = centre / positions.size()
		for data in stored_data:
			data["position"] -= centre
	
	for item in used_counts:
		GlobalTracker.remove_stalks(item, used_counts[item])
	
	var bouquet = BouquetsResource.new()
	bouquet.stalks = stored_data
	bouquet.texture = preload("res://Graphics/Bouquet.png")
	bouquet.description = "A hand-made bouquet of flowers!"
	bouquet.item_type = ShopsResource.ItemType.Bouquet
	GlobalTracker.update_inventory_item_count(bouquet, 1)
	
	hide()
	for child in stalks_holder.get_children():
		child.queue_free()
	finished_arranging.emit()

func _on_left_edge_pressed() -> void:
	wrap_bouquet()

func _on_right_edge_pressed() -> void:
	wrap_bouquet()
