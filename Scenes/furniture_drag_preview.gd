extends Sprite2D
@export var collider_ref : CollisionShape2D
@export var standing_indicator_ref : Sprite2D


func _process(delta: float) -> void:
	if %StandIndicators.get_child_count() > 0:
		for indicator in %StandIndicators.get_children():
			indicator.global_rotation = 0
func begin_dragging(item:Item)->void:
	texture = item.item_image
func make_preview_colliders(item_being_dragged)->void:
	var offset_amount_x : int = 0
	var offset_amount_y : int = 0
	var furniture_tiles_used: Array = item_being_dragged.get_occupied_cells()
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
	for spot in item_being_dragged.get_standing_spots():
		print("standing spot!")
		var standing_collider : CollisionShape2D = CollisionShape2D.new()
		var shape : RectangleShape2D = RectangleShape2D.new()
		var standing_icon : Sprite2D = standing_indicator_ref.duplicate()
		shape.size = Vector2(64, 64)
		standing_collider.shape = shape
		$StandIndicators.add_child(standing_collider)
		%StandIndicators.add_child(standing_icon)
		standing_collider.position = spot
		standing_icon.position = spot
		standing_icon.visible = true
		
	for tile in furniture_tiles_used:
		var new_collider : CollisionShape2D = CollisionShape2D.new()
		var shape : RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(64, 64)
		new_collider.shape = shape
		%PlaceDetector.add_child(new_collider)
		new_collider.position = Vector2(tile) * 64 + Vector2(32, 32) - center_offset

func collision_detector()->Area2D:
	return %PlaceDetector
