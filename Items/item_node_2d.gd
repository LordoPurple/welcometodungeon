extends Sprite2D

@export var collider : CollisionShape2D
var item_representing : Item
var dragging : bool = false
var mouse_offset = Vector2.ZERO
var mouse_inside : bool = false

func _process(delta: float) -> void:
	if dragging and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		dragging = false
	if dragging:
		position = get_global_mouse_position() + mouse_offset
		position.x = clamp(position.x, 0, get_parent().size.x)
		position.y = clamp(position.y, 0, get_parent().size.y)
		
func assign_item(item:Item)->void:
	item_representing = item
	self.texture = item.get_item_image()
	collider.shape = RectangleShape2D.new()
	collider.shape.size = self.texture.get_size() - Vector2(10,10)

func get_item()->Item:
	return item_representing
func _on_area_2d_mouse_entered() -> void:
	mouse_inside = true
	#print("mouse inside")



func _on_area_2d_mouse_exited() -> void:
	mouse_inside = false
	#print("mouse outside")
	


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed() and mouse_inside:
			print("clicked")
			mouse_offset = position - get_global_mouse_position()
			dragging = true
		else:
			dragging = false
	
