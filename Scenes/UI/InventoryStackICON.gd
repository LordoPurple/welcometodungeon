extends PanelContainer


var item_name : String
var item_image : Texture2D
var item_count : int
var item_resource : Resource
var holding_items:Array = []
var is_item_stack : bool = true
var draggable: bool = false
signal item_left_clicked(item)
func assign_items(items : Array, itemcount : int = 1)->void:
	holding_items = items
	item_count = itemcount
	item_image = items[0].item_image
	#print("Assigned stack")
	#print("Item should be ",items[0].get_item_type(), " and should have " ,itemcount)
	%ItemImage.texture = item_image
	if itemcount > 1:
		%ItemCount.text = str(itemcount)
		%CountContainer.visible = true
	else:
		%CountContainer.visible = false

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			item_left_clicked.emit(self)

func get_item_type()->String:
	if holding_items[0].get_item_type() == "furniture":
		return holding_items[0].get_furniture_type()
	else:
		return holding_items[0].get_item_type()
func is_stack()->bool:
	return is_item_stack
func get_item()->Item:
	return holding_items[0]
func get_items()->Array:
	return holding_items
func change_count(amount:int) -> void:
	item_count += amount
	#print("Items left:",item_count)
	%ItemCount.text = str(item_count)
	if item_count <= 1:
		%CountContainer.visible = false
	else:
		%CountContainer.visible = true
func remove_from_stack(item:Item)->void:
	holding_items.erase(item)
	if item_count == 0:
		queue_free()
#func use_item()->void:
	#
