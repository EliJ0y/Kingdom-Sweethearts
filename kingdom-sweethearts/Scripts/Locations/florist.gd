extends Node2D

@onready var description: Label = $"CanvasLayer/Shop Panel/Description"
@onready var price: Label = $"CanvasLayer/Shop Panel/Coins (Cost)/Price"

var selected_item
var number_of_stalks: int 

var trilliums = preload("res://Resources/Florist/Trilliums.tres")
var lavenders = preload("res://Resources/Florist/Lavenders.tres")
var anemones = preload("res://Resources/Florist/Anemones.tres")
var violets = preload("res://Resources/Florist/Violets.tres")
var roses = preload("res://Resources/Florist/Roses.tres")
var pansies = preload("res://Resources/Florist/Pansies.tres")
var carnations = preload("res://Resources/Florist/Carnations.tres")
var clematis = preload("res://Resources/Florist/Clematis.tres")

@onready var maptown_bgm = preload("res://Audio/Music/KSH_MapTown.wav")
@onready var vase_fx = preload("res://Audio/Sound/Vase Clink.wav")
@onready var coin_fx = preload("res://Audio/Sound/Coin Purchase.wav")

var in_confirm_stage = false
var multicoloured_flowers = false

func _ready() -> void:
	GlobalAudio.play_music(maptown_bgm)

func update_shop_panel():
	description.text = selected_item.description
	price.text = str((selected_item.price).to_int() * number_of_stalks)
	reset_to_buy()

func _on_trilliums_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = trilliums
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()

func _on_lavenders_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = lavenders
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()

func _on_anemones_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = anemones
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()

func _on_violets_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = violets
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()

func _on_roses_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = roses
	number_of_stalks = 1
	multicoloured_flowers = true
	update_shop_panel()

func _on_pansies_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = pansies
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()

func _on_carnations_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = carnations
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()

func _on_clematis_pressed() -> void:
	GlobalAudio.play_fx(vase_fx, -15)
	$"CanvasLayer/Shop Panel".show()
	selected_item = clematis
	number_of_stalks = 1
	multicoloured_flowers = false
	update_shop_panel()


func _on_back_pressed() -> void:
	reset_to_buy()
	if !in_confirm_stage:
		multicoloured_flowers = false
		$"CanvasLayer/Shop Panel/Not Enough Coins".hide()
		$"CanvasLayer/Shop Panel/Not Enough Space".hide()
		$"CanvasLayer/Shop Panel".hide()
	else:
		in_confirm_stage = false
		price.text = selected_item.price
		$"CanvasLayer/Shop Panel/Colour 1".hide()
		$"CanvasLayer/Shop Panel/Colour 2".hide()
		$"CanvasLayer/Shop Panel/Colour 3".hide()
		$"CanvasLayer/Shop Panel/Not Enough Coins".hide()
		$"CanvasLayer/Shop Panel/Not Enough Space".hide()

func _on_buy_1_stalk_pressed() -> void:
	number_of_stalks = 1
	update_shop_panel()
	in_confirm_stage = true
	if GlobalTracker.total_coins >= (int(selected_item.price) * number_of_stalks):
		$"CanvasLayer/Shop Panel/Buy 1 Stalk".hide()
		$"CanvasLayer/Shop Panel/Buy 2 Stalks".hide()
		$"CanvasLayer/Shop Panel/Buy 5 Stalks".hide()
		if multicoloured_flowers:
			$"CanvasLayer/Shop Panel/Colour 1".show()
			$"CanvasLayer/Shop Panel/Colour 1".text = selected_item.flower_colours[0]
			$"CanvasLayer/Shop Panel/Colour 2".show()
			$"CanvasLayer/Shop Panel/Colour 2".text = selected_item.flower_colours[1]
			$"CanvasLayer/Shop Panel/Colour 3".show()
			$"CanvasLayer/Shop Panel/Colour 3".text = selected_item.flower_colours[2]
		else:
			show_confirm_at($"CanvasLayer/Shop Panel/Buy 1 Stalk")
	else:
		in_confirm_stage = true
		$"CanvasLayer/Shop Panel/Buy 1 Stalk".hide()
		$"CanvasLayer/Shop Panel/Buy 2 Stalks".hide()
		$"CanvasLayer/Shop Panel/Buy 5 Stalks".hide()
		$"CanvasLayer/Shop Panel/Not Enough Coins".show()


func _on_buy_2_stalks_pressed() -> void:
	number_of_stalks = 2
	update_shop_panel()
	in_confirm_stage = true
	if GlobalTracker.total_coins >= (int(selected_item.price) * number_of_stalks):
		$"CanvasLayer/Shop Panel/Buy 1 Stalk".hide()
		$"CanvasLayer/Shop Panel/Buy 2 Stalks".hide()
		$"CanvasLayer/Shop Panel/Buy 5 Stalks".hide()
		if multicoloured_flowers:
			$"CanvasLayer/Shop Panel/Colour 1".show()
			$"CanvasLayer/Shop Panel/Colour 1".text = selected_item.flower_colours[0]
			$"CanvasLayer/Shop Panel/Colour 2".show()
			$"CanvasLayer/Shop Panel/Colour 2".text = selected_item.flower_colours[1]
			$"CanvasLayer/Shop Panel/Colour 3".show()
			$"CanvasLayer/Shop Panel/Colour 3".text = selected_item.flower_colours[2]
		else:
			show_confirm_at($"CanvasLayer/Shop Panel/Buy 2 Stalks")
	else:
		in_confirm_stage = true
		$"CanvasLayer/Shop Panel/Buy 1 Stalk".hide()
		$"CanvasLayer/Shop Panel/Buy 2 Stalks".hide()
		$"CanvasLayer/Shop Panel/Buy 5 Stalks".hide()
		$"CanvasLayer/Shop Panel/Not Enough Coins".show()

func _on_buy_5_stalks_pressed() -> void:
	number_of_stalks = 5
	update_shop_panel()
	in_confirm_stage = true
	if GlobalTracker.total_coins >= (int(selected_item.price) * number_of_stalks):
		$"CanvasLayer/Shop Panel/Buy 1 Stalk".hide()
		$"CanvasLayer/Shop Panel/Buy 2 Stalks".hide()
		$"CanvasLayer/Shop Panel/Buy 5 Stalks".hide()
		if multicoloured_flowers:
			$"CanvasLayer/Shop Panel/Colour 1".show()
			$"CanvasLayer/Shop Panel/Colour 1".text = selected_item.flower_colours[0]
			$"CanvasLayer/Shop Panel/Colour 2".show()
			$"CanvasLayer/Shop Panel/Colour 2".text = selected_item.flower_colours[1]
			$"CanvasLayer/Shop Panel/Colour 3".show()
			$"CanvasLayer/Shop Panel/Colour 3".text = selected_item.flower_colours[2]
		else:
			show_confirm_at($"CanvasLayer/Shop Panel/Buy 5 Stalks")
	else:
		in_confirm_stage = true
		$"CanvasLayer/Shop Panel/Buy 1 Stalk".hide()
		$"CanvasLayer/Shop Panel/Buy 2 Stalks".hide()
		$"CanvasLayer/Shop Panel/Buy 5 Stalks".hide()
		$"CanvasLayer/Shop Panel/Not Enough Coins".show()

func _on_colour_1_pressed() -> void:
	$"CanvasLayer/Shop Panel/Colour 1".hide()
	$"CanvasLayer/Shop Panel/Colour 2".hide()
	$"CanvasLayer/Shop Panel/Colour 3".hide()
	show_confirm_at($"CanvasLayer/Shop Panel/Colour 1")
	selected_item = GlobalTracker.rose_colours[0]

func _on_colour_2_pressed() -> void:
	$"CanvasLayer/Shop Panel/Colour 1".hide()
	$"CanvasLayer/Shop Panel/Colour 2".hide()
	$"CanvasLayer/Shop Panel/Colour 3".hide()
	show_confirm_at($"CanvasLayer/Shop Panel/Colour 2")
	selected_item = GlobalTracker.rose_colours[1]

func _on_colour_3_pressed() -> void:
	$"CanvasLayer/Shop Panel/Colour 1".hide()
	$"CanvasLayer/Shop Panel/Colour 2".hide()
	$"CanvasLayer/Shop Panel/Colour 3".hide()
	show_confirm_at($"CanvasLayer/Shop Panel/Colour 3")
	selected_item = GlobalTracker.rose_colours[2]

func show_confirm_at(button: Control):
	var confirm_button = $"CanvasLayer/Shop Panel/Confirm"
	confirm_button.position = button.position + button.size / 2 - confirm_button.size / 2
	$"CanvasLayer/Shop Panel/Confirm".show()

func _on_confirm_pressed() -> void:
	if GlobalTracker.player_inventory.inventory.size() < 8 or GlobalTracker.player_inventory.inventory.has(selected_item):
		GlobalAudio.play_fx(coin_fx, -25)
		GlobalTracker.update_inventory_item_count(selected_item, number_of_stalks)
		GlobalTracker.total_coins -= (int(selected_item.price) * number_of_stalks)
		reset_to_buy()
		$"CanvasLayer/Shop Panel".hide()
	else:
		$"CanvasLayer/Shop Panel/Confirm".hide()
		$"CanvasLayer/Shop Panel/Not Enough Space".show()

func reset_to_buy():
	$"CanvasLayer/Shop Panel/Buy 1 Stalk".show()
	$"CanvasLayer/Shop Panel/Buy 2 Stalks".show()
	$"CanvasLayer/Shop Panel/Buy 5 Stalks".show()
	$"CanvasLayer/Shop Panel/Confirm".hide()
