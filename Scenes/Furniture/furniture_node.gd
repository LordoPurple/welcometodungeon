extends Node2D

var furniture_resource : Resource
var furniture_id : int
var placement_tiles: Array[Vector2i] = []
@onready var collision_holder: StaticBody2D = %Colliders
const STANDING_INDICATOR = preload("uid://baiggbe6asmgu")


func _process(delta: float) -> void:
	for icon in %StandSpots.get_children():
		icon.global_rotation = 0.0
func assign_furniture(item:Item,placement:Array[Vector2i]):
	furniture_resource = item
	placement_tiles = placement
	%FurnitureBody.texture = item.get_item_image()
	make_colliders()
	if item.get_furniture_type() == "counter":
		check_if_main_counter_assigned()
func make_colliders()->void:
	var offset_amount_x : int = 0
	var offset_amount_y : int = 0
	var furniture_tiles_used: Array = furniture_resource.get_occupied_cells()
	var min_x = 0
	var max_x = 0
	var min_y = 0
	var max_y = 0

	for cell in furniture_tiles_used:
		min_x = mini(min_x, cell.x)
		max_x = maxi(max_x, cell.x)
		min_y = mini(min_y, cell.y)
		max_y = maxi(max_y, cell.y)

	var center_offset = Vector2((min_x + max_x) * 32 + 32, (min_y + max_y) * 32 + 32)
	for spot in furniture_resource.get_standing_spots():
		print("standing spot!")
		var standing_icon : Sprite2D = %StandingIndicator.duplicate()
		var standing_collider : CollisionShape2D = CollisionShape2D.new()
		var shape : RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(63, 63)
		standing_collider.shape = shape
		%StandColliders.add_child(standing_collider)
		%StandSpots.add_child(standing_icon)
		standing_collider.position = spot
		standing_icon.position = spot
		standing_icon.global_rotation = 0
		standing_icon.visible = true
	for tile in furniture_tiles_used:
		var new_collider : CollisionShape2D = CollisionShape2D.new()
		var shape : RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(63, 63)
		new_collider.shape = shape
		collision_holder.add_child(new_collider)
		new_collider.position = Vector2(tile) * 64 + Vector2(32, 32) - center_offset
	collision_holder.get_child(0).queue_free()
func show_stand_icons(on:bool)->void:
	if on:
		%StandSpots.visible = true
	else:
		%StandSpots.visible = false
func check_if_main_counter_assigned()->void:
	var already_have_counter : bool = false
	if StoreInfo.furniturePlaced.size() > 0:
		for furniture in StoreInfo.furniturePlaced:
			if furniture.get_furniture_type() == "counter":
				already_have_counter = true
			else:
				StoreInfo.assign_main_counter(self)
				print("New main counter assigned")
	else:
		StoreInfo.assign_main_counter(self)
		print("New main counter assigned")
func get_furniture_resource()->Resource:
	return furniture_resource
