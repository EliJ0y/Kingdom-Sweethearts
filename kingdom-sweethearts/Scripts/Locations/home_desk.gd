extends Node2D
@onready var home_bgm = preload("res://Audio/Music/KSH_HomeScrolls.wav")
@onready var book_fx = preload("res://Audio/Sound/Book OpenClose.wav")
@onready var tips_resource = preload("res://Resources/Tips.tres")

@onready var stalks_bundle: Button = $"Stalks Bundle"
@onready var stalks_holder: Node2D = $"Stalks Bundle/Stalks Holder"
@onready var bouquet_minigame: Node2D = $"Bouquet Minigame"
@onready var bouquets_holder: Node2D = $"Bouquets Holder"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalAudio.play_music(home_bgm)
	update_tips_board()
	bouquet_minigame.finished_arranging.connect(on_bouquet_finished)
	show_scrolls_holder()
	draw_stalks_bundle()
	draw_bouquets()
	if GlobalTracker.new_game == true:
		$Navigation.process_mode = Node.PROCESS_MODE_DISABLED
		$"Kingdom Book".process_mode = Node.PROCESS_MODE_DISABLED
		$"Holder Control".process_mode = Node.PROCESS_MODE_DISABLED
		$"Context Control".visible = true
		$"Context Control/Context".text = "We are deeply honoured to have such an esteemed individual matchmake the kingdom's nobles. Every day, the necessary scrolls shall be delivered to you.\n\nThe kingdom's future lies in your hands!"
	else:
		$Navigation.process_mode = Node.PROCESS_MODE_INHERIT
		$"Kingdom Book".process_mode = Node.PROCESS_MODE_INHERIT
		$"Holder Control".process_mode = Node.PROCESS_MODE_INHERIT
		$"Context Control".visible = false

func _input(event: InputEvent) -> void:
	if GlobalTracker.new_game:
		var left_click = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()
		if Input.is_action_just_pressed("ui_accept") or left_click:
			$"Context Control".visible = false
			GlobalTracker.new_game = false
			$Panel.visible = true
			$"Scroll Icon".visible = true

func _on_scroll_icon_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/scrolls.tscn")
	$Panel.visible = false
	$"Scroll Icon".visible = false

func update_tips_board():
	if GlobalTracker.current_level == 1 and GlobalTracker.unread_scrolls == true:
		$"Quest 1".hide()
		$"Quest 2".hide()
		$"Quest 1/Label".text = ""
		$"Quest 2/Label".text = ""
	else:
		$"Quest 1".show()
		$"Quest 2".show()
		$"See More Tips".show()
		var available_tips = range(tips_resource.tips.size())
		var first_tip = available_tips.pick_random()
		available_tips.erase(first_tip)
		var second_tip = available_tips.pick_random()
		$"Quest 1/Label".text = tips_resource.tips[first_tip]
		$"Quest 1/Label".add_theme_font_override("font", tips_resource.font_type)
		$"Quest 2/Label".text = tips_resource.tips[second_tip]
		$"Quest 2/Label".add_theme_font_override("font", tips_resource.font_type)

func _on_see_more_tips_pressed() -> void:
	update_tips_board()

func _on_kingdom_book_pressed() -> void:
	GlobalAudio.play_fx(book_fx, 10)
	GlobalTracker.book_objective_marker_shown = true
	get_tree().change_scene_to_file("res://Scenes/kingdom_book.tscn")


func show_scrolls_holder():
	if GlobalTracker.unread_scrolls == false:
		var level = GlobalTracker.get_current_level()
		$"Holder Control/Scroll 1".visible = true
		$"Holder Control/Scroll 1".texture_normal = level.scrolls[0].texturebutton
		$"Holder Control/Scroll 2".visible = true
		$"Holder Control/Scroll 2".texture_normal = level.scrolls[1].texturebutton

func disable_holder_scrolls(is_disabled: bool):
	$"Holder Control/Scroll 1".disabled = is_disabled
	$"Holder Control/Scroll 2".disabled = is_disabled

func holder_review_scrolls():
	disable_holder_scrolls(true)
	var review_scrolls = load("res://Scenes/review_scrolls.tscn").instantiate()
	get_tree().current_scene.add_child(review_scrolls)
	review_scrolls.tree_exited.connect(disable_holder_scrolls.bind(false))

func _on_scroll_1_pressed() -> void:
	holder_review_scrolls()

func _on_scroll_2_pressed() -> void:
	holder_review_scrolls()

func _on_scroll_1_mouse_entered() -> void:
	var scroll_1 = $"Holder Control/Scroll 1"
	var scroll_1_tween = get_tree().create_tween()
	
	var nudge = randf_range(2, 6) * [-1, 1].pick_random()
	var scroll_1_movement = clampf(scroll_1.position.x + nudge, 65, 130)
	#possibly add some rotation at some point
	
	scroll_1_tween.tween_property(scroll_1, "position:x", scroll_1_movement, 0.1)

func _on_scroll_2_mouse_entered() -> void:
	var scroll_2 = $"Holder Control/Scroll 2"
	var scroll_2_tween = get_tree().create_tween()
	
	var nudge = randf_range(2, 6) * [-1, 1].pick_random()
	var scroll_2_movement = clampf(scroll_2.position.x + nudge, 175, 230)
	#possibly add some rotation at some point
	
	scroll_2_tween.tween_property(scroll_2, "position:x", scroll_2_movement, 0.1)


#minigames code
func draw_stalks_bundle():
	for stalk in stalks_holder.get_children():
		stalk.queue_free()
	
	var stalks = GlobalTracker.get_stalks_in_bouquet()
	stalks_bundle.visible = !stalks.is_empty()
	
	for i in stalks.size():
		var sprite = Sprite2D.new()
		sprite.texture = GlobalTracker.get_flower_texture(stalks[i])
		sprite.rotation_degrees = randf_range(11, 20) * [-1, 1].pick_random()
		var is_flipped = randf() < 0.5
		sprite.flip_h = is_flipped
		if !is_flipped:
			sprite.position = Vector2(-10.0, (randf_range(2.0, 10.0) * [-1, 1].pick_random()))
		else:
			sprite.position = Vector2(8.0, (randf_range(2.0, 10.0) * [-1, 1].pick_random()))
		var knot_point = 0.10
		var height = sprite.texture.get_height()
		sprite.offset = Vector2(0, -height * knot_point)
		stalks_holder.add_child(sprite)

func _on_stalks_bundle_pressed() -> void:
	stalks_bundle.hide()
	$"Kingdom Book".process_mode = Node.PROCESS_MODE_DISABLED
	$"Holder Control".process_mode = Node.PROCESS_MODE_DISABLED
	$Navigation.process_mode = Node.PROCESS_MODE_DISABLED
	bouquet_minigame.start()

func on_bouquet_finished():
	stalks_bundle.show()
	$"Kingdom Book".process_mode = Node.PROCESS_MODE_INHERIT
	$"Holder Control".process_mode = Node.PROCESS_MODE_INHERIT
	$Navigation.process_mode = Node.PROCESS_MODE_INHERIT
	draw_stalks_bundle()
	draw_bouquets()

func draw_bouquets():
	for bouquet in bouquets_holder.get_children():
		bouquet.queue_free()
	
	var bouquet_index = 0
	
	for item in GlobalTracker.player_inventory.inventory:
		if item is BouquetsResource:
			var bouquet_node = Node2D.new()
			
			var x_offset = 0.0
			var y_offset = -bouquet_index * 10.0
			if bouquet_index > 0:
				var layer = ceili(float(bouquet_index) / 2.0)
				var direction
				if bouquet_index % 2 == 0:
					direction = 1.0
				else:
					direction = -1.0
				x_offset = layer * 15.0 * direction
			bouquet_node.position = Vector2(x_offset, y_offset)
			bouquet_node.z_index = bouquet_index
			
			var wrapped_bouquet = Sprite2D.new()
			wrapped_bouquet.texture = preload("res://Graphics/Bouquet.png")
			wrapped_bouquet.scale = Vector2(1.4, 1.4)
			bouquet_node.add_child(wrapped_bouquet)
			
			for stalk_data in item.stalks:
				var sprite = Sprite2D.new()
				sprite.texture = GlobalTracker.get_flower_texture(stalk_data["flower"])
				sprite.position = stalk_data["position"]
				sprite.rotation = stalk_data["rotation"]
				sprite.flip_h = stalk_data["flipped"]
				bouquet_node.add_child(sprite)
			bouquets_holder.add_child(bouquet_node)
			bouquet_index += 1
