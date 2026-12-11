extends PanelContainer
var items_for_sale : Array[Item]
@export var Store : Node3D
signal make_offer
func add_to_sale(item:Item)->void:
	items_for_sale.append(item)
	print("Added to receipt: ", item.get_item_ID())
	var item_listing : HBoxContainer = ScenePaths.PURCHASE_ITEM_AND_PRICE.instantiate()
	item_listing.set_item(item)
	item_listing.price_changed.connect(get_total)
	%ItemsSelling.add_child(item_listing)
	get_total()
func get_items_and_prices()->Dictionary[Item,Vector3]:
	var items_and_prices:Dictionary[Item,Vector3]
	for price_tag in %ItemsSelling.get_children():
		items_and_prices[price_tag.get_item()] = price_tag.get_price()

	return items_and_prices
func get_total()->void:
	var total : Vector3i
	%FinalPrice.text = ""
	for child in %ItemsSelling.get_children():
		total += child.get_price()
		#print("FUll price is: ", total)
	if total.x > 0:
		%FinalPrice.text += str(total.x) + "g"
	if total.y > 0:
		if total.x > 0:
			%FinalPrice.text += ", "
		%FinalPrice.text += str(total.y) + "s"
	if total.z > 0:
		if total.y > 0 or total.x >0:
			%FinalPrice.text += ", "
		%FinalPrice.text += str(total.z) + "c"
	#print(%FinalPrice.text)



func _on_texture_button_pressed() -> void:
	make_offer.emit()
