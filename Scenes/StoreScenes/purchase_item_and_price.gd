extends HBoxContainer
var item_being_sold:Item
@export var gold_coins : LineEdit
@export var silver_coins: LineEdit
@export var copper_coins: LineEdit
var item_price:Vector3i
signal price_changed

func set_item(item:Item)->void:
	item_being_sold = item
	%ItemName.text = item.get_item_name()
	set_value(item.get_est_value())


func set_value(value:Vector3i)->void:
	#print("Gold: ", value.x,"Silver: ", value.y,"Copper: ", value.z)
	item_price = value
	gold_coins.text = str(value.x)
	if value.x > 0:
		%GoldHBox.show()
	else:
		%GoldHBox.hide()
	silver_coins.text = str(value.y)
	if value.y > 0:
		%SilverHBox.show()
	else:
		%SilverHBox.hide()
	copper_coins.text = str(value.z)
	if value.z > 0:
		%CopperHBox.show()
	else:
		%CopperHBox.hide()
	if value.x <= 0 and value.y <= 0 and value.z <= 0:
		%CopperHBox.show()
func get_item()->Item:
	return item_being_sold
func get_price()->Vector3i: 
	return Vector3i(item_price)

func save_price_change() -> void:
	item_price.x = int(gold_coins.text)
	item_price.y = int(silver_coins.text)
	item_price.z = int(copper_coins.text)
	set_value(item_price)
	price_changed.emit()
	
func _on_gold_coins_text_submitted(new_text: String) -> void:
	item_price.x = int(new_text)
	save_price_change()
func _on_silver_coins_text_submitted(new_text: String) -> void:
	item_price.y = int(new_text)
	save_price_change()
func _on_copper_coins_text_submitted(new_text: String) -> void:
	item_price.z = int(new_text)
	save_price_change()


func _on_gold_coins_editing_toggled(toggled_on: bool) -> void:
	if toggled_on:
		%GoldHBox.show()
		%SilverHBox.show()
		%CopperHBox.show()
func _on_silver_coins_editing_toggled(toggled_on: bool) -> void:
	if toggled_on:
		%GoldHBox.show()
		%SilverHBox.show()
		%CopperHBox.show()
func _on_copper_coins_editing_toggled(toggled_on: bool) -> void:
	if toggled_on:
		%GoldHBox.show()
		%SilverHBox.show()
		%CopperHBox.show()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if not gold_coins.get_global_rect().has_point(get_global_mouse_position()) \
		and not silver_coins.get_global_rect().has_point(get_global_mouse_position()) \
		and not copper_coins.get_global_rect().has_point(get_global_mouse_position()):
			save_price_change()
			gold_coins.release_focus()
			silver_coins.release_focus()
			copper_coins.release_focus()
