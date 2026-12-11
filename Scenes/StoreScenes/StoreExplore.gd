extends Node2D


@export var floor_tilemap : TileMapLayer
@export var wall_tilemap: TileMapLayer
@export var furniture_inventory_menu : Control
@export var select_indicator: Sprite2D
@export var stand_indicator : Sprite2D
@export var walls_layer : NinePatchRect
@export var floor_size : Vector2i
var furniture_occupied_tiles: Dictionary = {}
var selected_cell : Vector2i
@onready var drag_preview: Sprite2D
const FURNITURE_NODE = preload("uid://kbrs7go78wjn")

var item_being_dragged : Resource
var dragging : bool = false
var tile_size : int = 32
var walls_margin : int = 18
##---------------------------------- DEBUGGING VARS
@export var counter_startpoint : Vector2i

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_floor_size()
	furniture_inventory_menu.item_dragging.connect(furniture_adding)
	preset_furniture()
	#debug_set_counter()
	#return

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	stand_indicator.global_rotation = 0.0
	selected_cell = floor_tilemap.local_to_map(floor_tilemap.to_local(get_global_mouse_position()))
	#
#
	##Stick indicator and dragged item to mouse
	if item_being_dragged:
		var offset_x = (item_being_dragged.item_grid_size().x * 32) - 32
		var offset_y = (item_being_dragged.item_grid_size().y * 32) - 32

		var offset = Vector2(offset_x, offset_y).rotated(deg_to_rad(select_indicator.rotation_degrees))

		select_indicator.global_position = floor_tilemap.to_global(floor_tilemap.map_to_local(selected_cell)) + offset

		drag_preview.global_position = select_indicator.global_position	

		
func set_floor_size() -> void:
	var floor_x = floor_size.x
	var floor_y = floor_size.y
	StoreInfo.save_floor_dimensions(floor_size)
	##Set floor tiles based on floor size
	for x in range(floor_x):
		for y in range(floor_y):
			floor_tilemap.set_cell(Vector2i(x, y), 0, Vector2i(1, 0))
	##Set walls? Maybe?
	for x in range(floor_x):
		wall_tilemap.set_cell(Vector2i(x, -1), 0, Vector2i(0, 0))
		wall_tilemap.set_cell(Vector2i(x, floor_y), 0, Vector2i(0, 0),3)
	for y in range(floor_y):
		wall_tilemap.set_cell(Vector2i(-1, y), 0, Vector2i(0, 0),2)
		wall_tilemap.set_cell(Vector2i(floor_x, y), 0, Vector2i(0, 0),1)
	# Top-left: original
	wall_tilemap.set_cell(Vector2i(-1, -1), 0, Vector2i(2, 0), 0)
	# Top-right: 90°
	wall_tilemap.set_cell(Vector2i(floor_x, -1), 0, Vector2i(2, 0), 1)
	# Bottom-right: 180°
	wall_tilemap.set_cell(Vector2i(floor_x, floor_y), 0, Vector2i(2, 0), 2)
	# Bottom-left: 270°
	wall_tilemap.set_cell(Vector2i(-1, floor_y), 0, Vector2i(2, 0), 3)
	walls_layer.size = Vector2((floor_x * tile_size + walls_margin * 2), (floor_y * tile_size + walls_margin * 2))
	walls_layer.position = Vector2(-walls_margin,-walls_margin)


func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_T:
			debug_tools("STOREFRONT")
		if event.is_action("rotate_left"):
			select_indicator.rotation_degrees -= 90
			if roundi(select_indicator.rotation_degrees) == -90:
				select_indicator.rotation_degrees = 270
			if roundi(select_indicator.rotation_degrees) == 360:
				select_indicator.rotation_degrees = 0
			drag_preview.rotation_degrees = select_indicator.rotation_degrees
		if event.is_action("rotate_right"):
			select_indicator.rotation_degrees += 90
			if roundi(select_indicator.rotation_degrees) == 360:
				select_indicator.rotation_degrees = 0
			drag_preview.rotation_degrees = select_indicator.rotation_degrees
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if dragging:
				if drag_preview.collision_detector().has_overlapping_bodies():
					print("not placeable")
				else:
					add_furniture()
		if event.is_action("cancel"):
			if dragging:
				furniture_inventory_menu.cancel_drag()
				dragging = false
				item_being_dragged = null
				drag_preview.queue_free()
				select_indicator.visible = false
				clear_drag_preview()
				for piece in %FurnitureSet.get_children():
					piece.show_stand_icons(false)

func debug_tools(inputRequest : String)->void:
	if inputRequest == "STOREFRONT":
		GameManager.change_scene("STOREFRONT")
	return
func show_stand_icons(on:bool)->void:
	if on:
		if %FurnitureSet.get_child_count() > 0:
			for furniture in %FurnitureSet.get_children():
				furniture.show_stand_icons(true)
	else:
		for furniture in %FurnitureSet.get_children():
				furniture.show_stand_icons(false)
func furniture_adding(item_icon):
	#print("In Explore, dragging ", item.item_name)
	var furniture_preview_scene_ref : PackedScene = load(ScenePaths.Scene("FURNITURE_DRAG_PREVIEW"))
	var furniture_preview = furniture_preview_scene_ref.instantiate()
	drag_preview = furniture_preview
	select_indicator.rotation_degrees = 0
	drag_preview.rotation_degrees = 0
	add_child(furniture_preview)
	furniture_preview.begin_dragging(item_icon.item_resource)
	show_stand_icons(true)

	dragging = true
	item_being_dragged = item_icon.item_resource
	select_indicator.visible = true
	select_indicator.set_size(item_icon.item_size)
	furniture_preview.make_preview_colliders(item_icon.item_resource)
	
func add_furniture()->void:
	var tile_pos = floor_tilemap.local_to_map(floor_tilemap.to_local(get_global_mouse_position()))
	var furniture_final_tiles: Array[Vector2i]
	if floor_tilemap.get_used_rect().has_point(tile_pos):
		var furniture_tiles: Vector2i = selected_cell
		for tile in item_being_dragged.get_occupied_cells():
			var rotated_tiles: Vector2i = Vector2i(Vector2(tile).rotated(deg_to_rad(drag_preview.rotation_degrees)))
			var actual_tiles: Vector2i = furniture_tiles + rotated_tiles
			furniture_occupied_tiles[actual_tiles] = item_being_dragged
			furniture_final_tiles.append(actual_tiles)
		print("We're adding ", item_being_dragged.get_item_name(), " at ", furniture_tiles)
		var test_texture : Texture2D = item_being_dragged.get_item_image()
	var new_furniture : Node2D = FURNITURE_NODE.instantiate()
	%FurnitureSet.add_child(new_furniture)
	print("FINAL TILES: ", furniture_final_tiles)
	new_furniture.assign_furniture(item_being_dragged, furniture_final_tiles)
	new_furniture.show_stand_icons(false)
	item_being_dragged.save_location(selected_cell,drag_preview.rotation_degrees)
	StoreInfo.place_furniture(item_being_dragged,item_being_dragged.get_furniture_type())
	show_stand_icons(false)
	new_furniture.global_position = drag_preview.global_position
	new_furniture.rotation_degrees = drag_preview.rotation_degrees
	furniture_inventory_menu.remove_item_from_menu(item_being_dragged)
	dragging = false
	item_being_dragged = null
	select_indicator.visible = false
	clear_drag_preview()
func preset_furniture()->void:
	var starting_counter : Furniture = StoreInfo.furnitureInventory["counter"][0]
	starting_counter.save_location(Vector2i(1, 1), 0.0)
	var furniture_final_tiles : Array[Vector2i] = [Vector2i(1, 1)]
	var new_furniture : Node2D = FURNITURE_NODE.instantiate()
	var offset : Vector2 = Vector2(
	(starting_counter.item_grid_size().x * 32) - 32,
	(starting_counter.item_grid_size().y * 32) - 32
)

	
	%FurnitureSet.add_child(new_furniture)
	new_furniture.assign_furniture(starting_counter, furniture_final_tiles)
	new_furniture.show_stand_icons(false)
	new_furniture.global_position = floor_tilemap.to_global(floor_tilemap.map_to_local(Vector2i(1, 1))) + offset

	StoreInfo.place_furniture(starting_counter, "counter")
func clear_drag_preview()->void:
	drag_preview.queue_free()
