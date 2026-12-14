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
	%ItemName.text = item_representing.get_item_name()
	%Category.text = str(item.get_item_type()).capitalize()
	if item.get_item_type() == "weapon":
		%Category.text += str(" (" + item.get_weapon_type().capitalize() + ")")
	elif item.get_item_type() == "armor":
		%Category.text += str(" (" + item.slot_worn().capitalize() + ")")
	var item_est_value : Dictionary = item.estimate_value()
	%EstValue.text += str(ItemRegistry.convert_to_string(item_est_value["min"])) + " - " + str(ItemRegistry.convert_to_string(item_est_value["max"]))
	%HighestSold. text += str(ItemRegistry.convert_to_string(PlayerManager.highest_sold_value(item)))
	for tag in item.get_item_tags():
		%tags.text += tag + "  "
func show_pricetag(on : bool)->void:
	if on:
		%PriceTag.show()
	else:
		%PriceTag.hide()
func get_item()->Item:
	return item_representing
func _on_area_2d_mouse_entered() -> void:
	show_pricetag(true)
	mouse_inside = true
	#print("mouse inside")
func _on_area_2d_mouse_exited() -> void:
	mouse_inside = false
	#print("mouse outside")
	show_pricetag(false)


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed() and mouse_inside:
			print("clicked")
			mouse_offset = position - get_global_mouse_position()
			dragging = true
		else:
			dragging = false
	
