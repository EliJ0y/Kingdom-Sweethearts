extends Node2D

signal finished_arranging

@onready var home_desk_area: Rect2 = $"Home Desk Area".get_rect()
@onready var paper_area: Rect2 = $"Paper Area".get_rect()
@onready var placement_area: Rect2 = $"Placement Area".get_rect()
@onready var flip_horizontal_icon: TextureButton = $"Flip Horizontal Icon"
@onready var rotate_icon: TextureButton = $"Rotate Icon"
@onready var stalks_holder: Node2D = $"Stalks Holder"
@onready var icon_renderer: SubViewport = $"Icon Renderer"
@onready var icon_content: Node2D = $"Icon Renderer/Icon Content"

var individual_stalk_scene = preload("res://Scenes/Minigames/bouquet_stalk.tscn")

var selected_stalk: Sprite2D = null
var is_rotating  = false
var mouse_rotate_start_x = 0.0
var stalk_rotate_start_degree = 0.0

var dragged_stalk: Sprite2D = null
var drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	flip_horizontal_icon.hide()
	rotate_icon.hide()
	flip_horizontal_icon.pressed.connect(on_flip_pressed)
	rotate_icon.button_down.connect(on_rotate_button_down)
	rotate_icon.button_up.connect(on_rotate_button_up)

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

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and is_rotating and selected_stalk:
		var delta_x = get_global_mouse_position().x - mouse_rotate_start_x
		selected_stalk.rotation_degrees = clamp(stalk_rotate_start_degree + delta_x, -30, 30)
	

func pick_stalk():
	var stalks = stalks_holder.get_children()
	stalks.reverse()
	for stalk in stalks:
		var local = stalk.to_local(get_global_mouse_position())
		if stalk.get_rect().has_point(local) and stalk.is_pixel_opaque(local):
			selected_stalk = stalk
			flip_horizontal_icon.show()
			rotate_icon.show()
			dragged_stalk = stalk
			drag_offset = stalk.position - get_local_mouse_position()
			#bring the stalk being moved to the front
			stalks_holder.move_child(stalk, -1)
			return
	
	selected_stalk = null
	flip_horizontal_icon.hide()
	rotate_icon.hide()

func drop_stalk():
	if dragged_stalk == null:
		return
	if paper_area.has_point(dragged_stalk.position) and !placement_area.has_point(dragged_stalk.position):
		dragged_stalk.position = dragged_stalk.position.clamp(placement_area.position, placement_area.end)
	dragged_stalk = null

func on_flip_pressed():
	if selected_stalk != null:
		selected_stalk.flip_h = !selected_stalk.flip_h

func on_rotate_button_down():
	is_rotating = true
	mouse_rotate_start_x = get_global_mouse_position().x
	stalk_rotate_start_degree = selected_stalk.rotation_degrees

func on_rotate_button_up():
	is_rotating = false

func render_bouquet_icon(stored_data: Array[Dictionary]) -> ImageTexture:
	for child in icon_content.get_children():
		child.queue_free()
	
	var wrapped_bouquet = Sprite2D.new()
	wrapped_bouquet.texture = preload("res://Graphics/Bouquet.png")
	icon_content.add_child(wrapped_bouquet)
	
	for stalk_data in stored_data:
		var sprite = Sprite2D.new()
		sprite.texture = GlobalTracker.get_flower_texture(stalk_data["flower"])
		sprite.scale = Vector2(0.7, 0.7)
		sprite.position = stalk_data["position"]
		sprite.rotation = stalk_data["rotation"]
		sprite.flip_h = stalk_data["flipped"]
		icon_content.add_child(sprite)
	
	await RenderingServer.frame_post_draw
	var image = icon_renderer.get_texture().get_image()
	return ImageTexture.create_from_image(image)

func wrap_bouquet():
	var stored_data: Array[Dictionary]
	var stalks_per_flower: Dictionary
	var positions: Array[Vector2]
	
	for stalk in stalks_holder.get_children():
		if placement_area.has_point(stalk.position):
			stored_data.append({
				"flower": stalk.item,
				"position": stalk.position,
				"rotation": stalk.rotation,
				"flipped": stalk.flip_h
			})
			stalks_per_flower[stalk.item] = stalks_per_flower.get(stalk.item, 0) + 1
			positions.append(stalk.position)
	
	#so the stalks' positions in the placement area translate to being in the bouquet
	if !positions.is_empty():
		var centre = Vector2.ZERO
		for pos in positions:
			centre += pos
		centre = centre / positions.size()
		for data in stored_data:
			data["position"] -= centre
	
	for item in stalks_per_flower:
		GlobalTracker.remove_stalks(item, stalks_per_flower[item])
	
	var bouquet = BouquetsResource.new()
	bouquet.stalks = stored_data
	bouquet.texture = await render_bouquet_icon(stored_data)
	bouquet.description = "A hand-made bouquet of flowers!"
	bouquet.item_type = ShopsResource.ItemType.Bouquet
	GlobalTracker.update_inventory_item_count(bouquet, 1)
	
	hide()
	selected_stalk = null
	flip_horizontal_icon.hide()
	rotate_icon.hide()
	for child in stalks_holder.get_children():
		child.queue_free()
	finished_arranging.emit()

func _on_left_edge_pressed() -> void:
	wrap_bouquet()

func _on_right_edge_pressed() -> void:
	wrap_bouquet()
