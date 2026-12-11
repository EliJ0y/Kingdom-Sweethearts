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
			stalks_holder.move_child(stalk, -1) # bring to the front
			return

func drop_stalk():
	if dragged_stalk == null:
		return
	if paper_area.has_point(dragged_stalk.position) and !placement_area.has_point(dragged_stalk.position):
		dragged_stalk.position = dragged_stalk.position.clamp(placement_area.position, placement_area.end)
	dragged_stalk = null
