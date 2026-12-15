extends Sprite2D

var item_being_dragged : Item

func begin_dragging(item:Item)->void:
	item_being_dragged = item
	texture = item.item_image
func clear_preview()->void:
	texture = null
	item_being_dragged = null
func get_dragged_item()->Item:
	return item_being_dragged
func collision_detector()->Area2D:
	return %PlaceDetector
