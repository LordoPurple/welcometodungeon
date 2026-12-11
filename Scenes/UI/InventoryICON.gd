extends PanelContainer


var item_name : String
var item_image : Texture2D
var item_count : int
var item_resource : Resource
var item_size : Vector2i
var is_item_stack: bool = false
var draggable: bool = false
signal item_left_clicked(item)
func assign_item(item : Resource)->void:
	item_resource = item
	item_count = 1
	item_image = item.item_image
	item_size = item.item_grid_size()
	#print("Assigned regular icon")
	%ItemImage.texture = item_image
	
func get_item_type()->String:
	if item_resource.get_item_type() == "furniture":
		return item_resource.get_furniture_type()
	else:
		return item_resource.get_item_type()
		
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			item_left_clicked.emit(self)
			#print("AY WEY IM CLICKED")
func item_reference()->Item:
	return item_resource
func is_stack()->bool:
	return is_item_stack
func drag() -> void:
	item_count -= 1
	#print("Items left:",item_count)
	%ItemCount.text = str(item_count)
	if item_count <= 1:
		%CountContainer.visible = false
	else:
		%CountContainer.visible = true
	if item_count < 1:
		visible = false

#func use_item()->void:
	#


func _on_mouse_entered() -> void:
	return
