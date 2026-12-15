extends PanelContainer
var items_for_sale : Array[Item]
var item_tag_connections : Dictionary[Item,HBoxContainer]
var NPC_offer : bool = false
var rolling_for_haggle:bool = false
var final_offer : bool = false
var NPC_budget : Vector3i 
var total_price:Vector3i
@export var Store : Node3D
signal make_offer
signal counteroffer
signal finalize_purchase
func add_to_sale(item:Item)->void:
	items_for_sale.append(item)
	print("Added to receipt: ", item.get_item_ID())
	var item_listing : HBoxContainer = ScenePaths.PURCHASE_ITEM_AND_PRICE.instantiate()
	item_listing.set_item(item)
	item_listing.price_changed.connect(get_total)
	%ItemsSelling.add_child(item_listing)
	item_tag_connections[item] = item_listing
	get_total()
func get_items_and_prices()->Dictionary[Item,Vector3]:
	var items_and_prices:Dictionary[Item,Vector3]
	for price_tag in %ItemsSelling.get_children():
		items_and_prices[price_tag.get_item()] = price_tag.get_price()

	return items_and_prices
func get_total()->Vector3i:
	var total : Vector3i = Vector3i(0,0,0)
	%FinalPrice.text = ""
	
	for child in %ItemsSelling.get_children():
		total += child.get_price()
		#print("FUll price is: ", total)
	total = ItemRegistry.convert_to_gold(ItemRegistry.convert_to_copper(total))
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
	if using_NPC_haggle_price():
		#print("using NPC haggle price")
		show_DC(false)
		rolling_for_haggle = false
	else:
		#print("NOT using NPC haggle price")
		show_DC(true)
		rolling_for_haggle = true
		%DC.text = str(calculate_haggle_DC())
	total_price = total
	
	if !within_budget():
		%BudgetLabel.show()
	else:
		%BudgetLabel.hide()
	return total
func show_DC(on:bool)->void:
	if on:
		%DifficultyLabel.show()
		%DC.show()
	else:
		%DifficultyLabel.hide()
		%DC.hide()
func toss_receipt()->void:
	items_for_sale.clear()
	item_tag_connections.clear()
	NPC_offer = false
	rolling_for_haggle = false
	final_offer = false
	NPC_budget = Vector3(0,0,0)
	total_price = Vector3(0,0,0)
	for listing in %ItemsSelling.get_children():
		listing.queue_free()
		NPC_offer = false
	
	hide()
func adjust_values(item_and_values:Dictionary,npc_haggling:bool = false)->void:
	for item in item_and_values.keys():
		item_tag_connections[item].set_value(ItemRegistry.convert_to_gold(item_and_values[item]),npc_haggling)
	get_total()
func refuse_items(refused_items:Array) ->void:
	for item in refused_items:
		item_tag_connections[item].scratch()
func NPC_haggle(accepted_items:Dictionary,haggling_items:Dictionary,refused_items:Array)->void:
	NPC_offer = true
	adjust_values(haggling_items,true)
	for item in refused_items:
		item_tag_connections[item].scratch()
	get_total()
func calculate_haggle_DC() -> int:
	var total_difference: float = 0
	var item_count: int = 0

	for item in item_tag_connections.keys():
		var listing: HBoxContainer = item_tag_connections[item]

		if listing.NPC_haggling:
			total_difference += listing.counteroffer_price_difference
			item_count += 1

	if item_count == 0:
		return 5

	var average_difference: float = total_difference / item_count
	var DC: int = 5 + maxi(0, roundi((average_difference - 0.1) * 30))

	return maxi(1, DC)
func set_NPC_budget(budget:Vector3i)->void:
	NPC_budget = budget
func within_budget()->bool:
	var withinbudget : bool = true
	if ItemRegistry.convert_to_copper(total_price) > ItemRegistry.convert_to_copper(NPC_budget):
		withinbudget = false
	return withinbudget
func using_NPC_haggle_price()->bool:
	var price_is_haggle_price: bool = true
	for listing in %ItemsSelling.get_children():
		if listing.NPC_haggling:
			if listing.get_price() > listing.get_haggle_price():
				price_is_haggle_price = false

	return price_is_haggle_price
func haggle_roll()->void:
	var roll = 2
	#var roll : int = randi_range(1,20)
	print("Haggle roll: ", roll)
	if roll >= int(%DC.text):
		print("Success roll, wow!")
		finalize_purchase.emit()
	else:
		Store.calculate_patience_loss()
		print("FAILURE YOU FAILED")
		final_offer = true
		for listing in %ItemsSelling.get_children():
			if listing.NPC_haggling:
				var npc_counteroffer : int = ItemRegistry.convert_to_copper(listing.haggle_price)
				var player_offer : int = ItemRegistry.convert_to_copper(listing.item_price)

				var concession_rate: float = lerpf(0.5, 0.1, float(Store.current_NPC.frugality) / 100.0)
				var new_counteroffer: int = npc_counteroffer
				if player_offer > npc_counteroffer:
					new_counteroffer += maxi(1, roundi((player_offer - npc_counteroffer) * concession_rate))
					if new_counteroffer >= player_offer:
						new_counteroffer = npc_counteroffer
					if new_counteroffer > npc_counteroffer:
						final_offer = false
				listing.haggle_price = ItemRegistry.convert_to_gold(new_counteroffer)
				listing.set_value(listing.haggle_price)
		counteroffer.emit(final_offer)
		rolling_for_haggle = false
func _on_texture_button_pressed() -> void:
	if within_budget():
		if !NPC_offer:
			if Store.requests_satisfied() and Store.unusable_items.is_empty():
				for listing in %ItemsSelling.get_children():
					listing.set_original_asking_price()
				make_offer.emit()
				return
			else:
				Store.deny_purchase("missingrequest")
		elif rolling_for_haggle:
			haggle_roll()
		else:
			finalize_purchase.emit()
