extends Node3D
## Dialogue
@export var dialog_bubble:CanvasLayer
@onready var queued_dialogue : String = ""
var char_dialog:Resource
## Store scene
@export var store_room : Node3D
const SPOTFINDER = preload("uid://bp2yl5wed2yj7")
@onready var player_cam = %PlayerView
## NPCs
@onready var shopper_1: Sprite2D = %Shopper1
@onready var NPC_queue : Array[NPC]
@onready var current_queue_number : int = 0
@onready var current_NPC : NPC
var remaining_patience: int = 10
## UI
@onready var price_tag: Control = %PriceTag
@onready var price_tag_allowed : bool = false
@onready var shopper_info: Control = %ShopperInfo

@onready var inventory_menu_open : bool = false
@onready var inventory_menu_locked : bool = false
@onready var shopper_info_showing : bool = false
## Item Dragging
@onready var dragging_item : bool = false
@onready var adding_item : bool = false
@onready var drag_preview : Sprite2D
@onready var allow_dropping : bool = false
@onready var items_on_counter: Array[Item]
## Sales vars
@onready var purchase_receipt : PanelContainer = %PurchaseReceipt
@onready var willingness_to_buy : Dictionary[Item,float]
var accepted_items: Dictionary[Item, int] = {}
var haggling_items: Dictionary[Item, int] = {}
var refused_items: Array[Item] = []
var requested_items : Array[Dictionary] = []
var requested_tags : Array[String] = []
var unusable_items : Dictionary[Item,String]

func _ready() -> void:
	AudioManager.play_music(AudioManager.PLACEHOLDER_PLAYERSHOP_2)
	%StockMenuContainer.stock_dragging.connect(drag_item)
	purchase_receipt.make_offer.connect(sales_attempt)
	purchase_receipt.finalize_purchase.connect(finalize_purchase)
	purchase_receipt.counteroffer.connect(NPC_haggle)
	%StockMenuContainer.opening_menu.connect(inventory_menu_is_open.bind(true))
	%StockMenuContainer.closing_menu.connect(inventory_menu_is_open.bind(false))
	#makes it so only one object can be hovered at a time
	get_viewport().physics_object_picking_first_only = true
	get_viewport().physics_object_picking_sort = true
	
	
	fill_NPC_queue()
	store_room.floor_and_ceiling_size(StoreInfo.store_floor_size())
	set_counter()
	set_furniture()
	
	%StockMenuContainer.closing_menu.connect(inventory_menu_is_open)
	
	dialog_bubble.dialogue_label.started_typing.connect(talkinganimate.bind(true))
	dialog_bubble.dialogue_label.finished_typing.connect(talkinganimate.bind(false))
	dialog_bubble.dialogue_label.skipped_typing.connect(talkinganimate.bind(false))
	
	dialog_bubble.dialogue_label.spoke.connect(AudioManager.play_text_blip)
	#dialog_bubble.dialogue_label.started_typing.connect(AudioManager.play_typing.bind(true))
	dialog_bubble.dialogue_label.finished_typing.connect(AudioManager.play_typing.bind(false))
	dialog_bubble.dialogue_label.skipped_typing.connect(AudioManager.play_typing.bind(false))
func _process(delta: float) -> void:
	if adding_item:
		price_tag.hide()
		drag_preview.global_position = get_viewport().get_mouse_position()
		if %CounterItemHolder.get_global_rect().has_point(get_viewport().get_mouse_position()):
			allow_dropping = true
		else:
			allow_dropping = false
	if dragging_item:
		price_tag.hide()
		
	price_tag.global_position = get_viewport().get_mouse_position()- price_tag.size / 2 + Vector2(0,-120)
	#price_tag.global_position = Vector2(50,0)
		
func set_counter()->void:
	var spot_finder : Node3D = SPOTFINDER.instantiate()
	var origin_tile : Vector2i = StoreInfo.main_counter.placement_tiles[0]
	spot_finder.position = Vector3(origin_tile.x*.5,0.5,origin_tile.y*.5)
	spot_finder.rotation_degrees.y = -StoreInfo.main_counter.rotation_degrees
	#spot_finder.position = Vector3(0.5,0,0.5)
	add_child(spot_finder)
	player_cam.position = (spot_finder.get_camera_point().global_position)
	player_cam.rotation = spot_finder.get_camera_point().global_rotation

func set_furniture()->void:
	print("Amount of furniture? ", StoreInfo.furniturePlaced.size())
	for piece in StoreInfo.furniturePlaced:
		if piece != StoreInfo.main_counter.get_furniture_resource():
			var furniture_added : Node3D = piece.get_model_scene().instantiate()
			var placement : Vector2i = piece.get_location()
			var rotation_set : float = piece.get_rotation()
			furniture_added.global_position = Vector3(placement.x*.5,0.25,placement.y*.5)
			furniture_added.rotation_degrees.y = -rotation_set
			%Furniture.add_child(furniture_added)
func dragging_item_active(on:bool,item:Item = null)->void:
	if on:
		print("draggin true")
		dragging_item = true
	else:
		print("draggin false")
		dragging_item = false
		AudioManager.play_sfx(item.drop_sound())
		if price_tag_allowed:
			show_item_pricetag(price_tag.item)

## ------------ NPC CONTROLS
func NPC_arrival()->void:
	return
func NPC_speak(dialogueChoice:String,cueSelect:String = "NA")->void:
	price_tag.hide()
	var dialog : Dictionary = DialogueChooser.get_dialogue(current_NPC.get_ID(),dialogueChoice)
	var cue : String
	if cueSelect == "NA":
		cue = dialog["cue"]
	else:
		cue = cueSelect
	%ShopperInfo.hide()
	DialogueManager.show_dialogue_balloon_scene(dialog_bubble,dialog["resource"],cue,[{"bubble" = dialog_bubble}])
	#DialogueManager.show_dialogue_balloon_scene(dialog_bubble,char_dialog,"test",[{"bubble" = dialog_bubble}])
	await DialogueManager.dialogue_ended
	if shopper_info_showing:
		%ShopperInfo.show()
	
func animate_NPC(bodypart:String,anim:String)->void:
	shopper_1.body_anim(bodypart,anim)
func talkinganimate(on:bool)->void:
	if on and dialog_bubble.active_NPC_speaking:
		animate_NPC("head","talking")
	else:
		animate_NPC("head","default")



func NPC_leave()->void:
	var tween : Tween = create_tween()
	tween.tween_property(shopper_1, "modulate:a", 0.0,0.5)
	await tween.finished
	shopper_1.clear_NPC_model()
	clean_up_purchase()	
func queue_dialogue(dialog:String)->void:
	queued_dialogue = dialog
	print("Queued dialogue: ", dialog)

## --------- Queue Manager
func fill_NPC_queue()->void:
	NPC_queue = ScheduleManager.player_shop_visitors()
	if NPC_queue.size() > 0:
		set_queue()
	print("No visitors!")
	#for visitor in NPC_queue:
		#print("AITE LEGGO: ",visitor.get_ID())
func set_queue()->void:
	set_NPC(NPC_queue[current_queue_number])
	#set_NPC(NPCManager.get_NPC("eikia"))
	return
func continue_queue()->void:
	current_queue_number += 1
	if current_queue_number < NPC_queue.size():
		set_queue()
	else:
		print("ALL DONE HERE")
func set_NPC(npc:NPC,shopperNO:int = 1)->void:
	var npcname = npc.get_ID()
	if shopperNO == 1:
		shopper_1.set_NPC_to_model(npcname)
	var tween : Tween = create_tween()
	tween.tween_property(shopper_1, "modulate:a", 1.0,0.5)
	await tween.finished
	#char_dialog = npc.get_dialogue()
	#print("NPC: ", npc.get_ID())
	#print("Dialogue: ", char_dialog)
	current_NPC = npc
	fill_requests()
	remaining_patience = current_NPC.get_stat("Patience")
	purchase_receipt.set_NPC_budget(current_NPC.get_money_held())
	%ShopperInfo.assign_shopper(current_NPC,requested_items,requested_tags)
	if StateManager.has_met(current_NPC.get_ID()):
		NPC_speak("shopping","greeting")
	else:
		NPC_speak("firstmeeting")
	#DialogueManager.show_dialogue_balloon_scene(dialog_bubble,char_dialog,"sup",[{"bubble" = dialog_bubble}])
func end_conversation()->void:
	var tween : Tween = create_tween()
	tween.tween_property(shopper_1, "modulate:a", 0.0,0.5)
	await tween.finished
	await get_tree().create_timer(1).timeout
	continue_queue()

##---- Sales Management
func start_sale()->void:
	%ShopperInfo.swap("vertical")
	#%ShopperInfo.show()
	purchase_receipt.show()
func fill_requests() -> void:
	#Add specific tag requests
	var liked_tags: Array = current_NPC.get_likes().duplicate()
	var tag_chance: float = randf()
	var tag_count: int = 0

	if tag_chance < 0.6:
		tag_count = 0
	elif tag_chance < 0.85:
		tag_count = 1
	else:
		tag_count = 2
	liked_tags.shuffle()
	for i in range(mini(tag_count, liked_tags.size())):
		requested_tags.append(liked_tags[i])
	#Add specific items and armro from needs
	var npc_needs: Dictionary = current_NPC.get_needs()
	for need in npc_needs.keys():
		if npc_needs[need] >= 0.9:
			if need == "weapon":
				set_request("type", "weapon")
				requested_items[-1]["weapon_type"] = current_NPC.preferred_weapons
				requested_items[-1]["handling"] = current_NPC.get_preferred_handling()
				
				#print("Weapon request added: ", requested_items[-1])
			elif need.ends_with("_armor"):
				set_request("type", "armor")
				requested_items[-1]["subtype"] = need
				#print("Armor request added: ", requested_items[-1])
func has_request(item_type: String) -> bool:
	if item_type == "tags":
		return not requested_tags.is_empty()

	for request in requested_items:
		if request["type"] == item_type:
			return true
	return false
func set_request(requestType: String, request: String) -> void:
	var new_request: Dictionary = {
		"type": "",
		"subtype": "",
		"weapon_type": [],
		"handling": ""
	}

	if requestType == "type":
		new_request["type"] = request
	elif requestType == "subtype":
		new_request["subtype"] = request
	else:
		print("Wrong request type")
		return
	requested_items.append(new_request)
func requests_satisfied() -> bool:
	var requested_item_found: bool = false

	for request in requested_items:
		for counteritem in items_on_counter:
			var item: Item = counteritem
			var item_matches: bool = false

			# Check body size
			if item.get_body_size() != "any" and item.get_body_size() != current_NPC.get_body_size():
				continue

			# Check class compatibility
			if item.get_item_type() == "weapon" or item.get_item_type() == "armor":
				if not item.classes_that_use().has(current_NPC.char_class()):
					continue

			if request["type"] == "weapon" and item.get_item_type() == "weapon":
				var weapon_type_matches: bool = request["weapon_type"].is_empty() or request["weapon_type"].has(item.get_weapon_type())
				var handling_matches: bool = request["handling"] == "either" or request["handling"] == item.weapon_handling()
				item_matches = weapon_type_matches and handling_matches

			elif request["type"] == "armor" and item.get_item_type() == "armor":
				item_matches = request["subtype"] == "" or request["subtype"] == item.slot_worn() + "_armor"

			if item_matches:
				requested_item_found = true

	if !requested_item_found:
		return false

	return true
func tags_satisfied() -> int:
	var satisfied_tags: Array[String] = []
	for request in requested_items:
		for counteritem in items_on_counter:
			var item: Item = counteritem
			var item_matches: bool = false
			if request["type"] == "weapon" and item.get_item_type() == "weapon":
				var weapon_type_matches: bool = request["weapon_type"].is_empty() or request["weapon_type"].has(item.get_weapon_type())
				var handling_matches: bool = request["handling"] == "either" or request["handling"] == item.weapon_handling()
				item_matches = weapon_type_matches and handling_matches

			elif request["type"] == "armor" and item.get_item_type() == "armor":
				item_matches = request["subtype"] == "" or request["subtype"] == item.slot_worn() + "_armor"

			if item_matches:
				for tag in requested_tags:
					if item.get_item_tags().has(tag) and not satisfied_tags.has(tag):
						satisfied_tags.append(tag)

	return satisfied_tags.size()
func deny_purchase(reason:String)->void:
	if reason == "missingrequest":
		NPC_speak("shopping","missingrequest")
	if reason == "unusable":
		NPC_speak("shopping","missingrequest")
func sales_attempt()->void:
	inventory_menu_locked = true
	var items_and_prices : Dictionary[Item, Vector3] = purchase_receipt.get_items_and_prices()
	var remaining_money: int = ItemRegistry.convert_to_copper(current_NPC.get_money_held())
	var items_by_need : Array[Dictionary] = []
	var disliked_item : bool = false
	#Checks how much we're breaking NPCs budget
	var total_asking_price: int = 0
	for price in items_and_prices.values():
		total_asking_price += ItemRegistry.convert_to_copper(price)
	var budget_ratio: float = 0.0
	if remaining_money > 0:
		budget_ratio = float(total_asking_price) / remaining_money
		
		
	for item in items_and_prices.keys():
		var item_need : float = get_item_need(item)

		items_by_need.append({
			"item": item,
			"need": item_need
		})
	#organize by need
	for item_index in range(items_by_need.size()):
		for comparison_index in range(item_index + 1, items_by_need.size()):
			if items_by_need[comparison_index]["need"] > items_by_need[item_index]["need"]:
				var temp = items_by_need[item_index]
				items_by_need[item_index] = items_by_need[comparison_index]
				items_by_need[comparison_index] = temp

	for entry in items_by_need:
		var item: Item = entry["item"]
		if not willingness_to_buy.has(item):
			calculate_cost_willingness(item)
		var preference_result: String = check_item_preferences(item)

		if preference_result == "disliked":
			refused_items.append(item)
			disliked_item = true
			continue
			
		if preference_result == "refused":
			refused_items.append(item)
			continue


		var asking_price: int = ItemRegistry.convert_to_copper(items_and_prices[item])
		
		var result: Dictionary = evaluate_price(item, asking_price, remaining_money, budget_ratio)
		match result["decision"]:
			"accepted":
				accepted_items[item] = result["price"]
				remaining_money -= result["price"]

			"haggling":
				haggling_items[item] = result["price"]
				remaining_money -= result["price"]

			"refused":
				refused_items.append(item)
			
	##reduces patience for each rejected item
	var refused_count: int = refused_items.size()
	var patience_loss: int = 0

	for item in range(refused_count):
		if item == 0:
			continue
		elif item == 1:
			patience_loss += 1
		elif item <= 3:
			patience_loss += 2
		else:
			patience_loss += 3

	remaining_patience = maxi(0, remaining_patience - patience_loss)

	print("Refused items: ", refused_count)
	print("Patience lost from refusals: ", patience_loss)
	print("Remaining patience: ", remaining_patience)
	if haggling_items.size() > 0:
		if refused_items.size() > 0:
			if disliked_item:
				purchase_receipt.refuse_items(refused_items)
				NPC_speak("shopping","dislike")
				await DialogueManager.dialogue_ended
		NPC_haggle()
	elif accepted_items.size() > 0 and refused_items.size() > 0:
		NPC_speak("shopping","partialacceptance")
		if disliked_item:
			purchase_receipt.refuse_items(refused_items)
			NPC_speak("shopping","dislike")
			await DialogueManager.dialogue_ended
		finalize_purchase()
	elif accepted_items.size() > 0:
		finalize_purchase()
	else:
		finalize_purchase(false)
func calculate_cost_willingness(item:Item):
	var true_value: int = ItemRegistry.convert_to_copper(item.get_true_value())
	var NPC_wealth : float = float(ItemRegistry.convert_to_copper(current_NPC.get_money_held())) / true_value
	var wealth_modifier : float = clampf(NPC_wealth / 10.0, 0.9, 1.1)
	var item_need: float = get_item_need(item)

	var random_willingness: float = randf_range(0.9, 1.0)

	var personal_value : int = roundi(true_value * (1.0 + (item_need * 0.25)) * random_willingness * wealth_modifier)

	willingness_to_buy[item] = personal_value
func calculate_patience_loss() -> void:
	var total_difference: float = 0.0
	var item_count: int = 0

	for item in purchase_receipt.item_tag_connections.keys():
		var listing: HBoxContainer = purchase_receipt.item_tag_connections[item]


		var personal_value: int = willingness_to_buy[item]
		var npc_offer: int = ItemRegistry.convert_to_copper(listing.get_haggle_price())
		var player_offer: int = ItemRegistry.convert_to_copper(listing.get_price())

		var value_difference: float = maxf(0.0, float(player_offer - personal_value) / personal_value)
		var offer_difference: float = maxf(0.0, float(player_offer - npc_offer) / npc_offer)

		var combined_difference: float = (value_difference * 0.7) + (offer_difference * 0.3)

		total_difference += combined_difference
		item_count += 1

	if item_count == 0:
		return

	var average_difference: float = total_difference / item_count
	var patience_loss: int = 0
	print("Average difference: ", average_difference)
	if average_difference >= 0.75:
		patience_loss = 6
	elif average_difference >= 0.50:
		patience_loss = 5
	elif average_difference >= 0.30:
		patience_loss = 3
	elif average_difference >= 0.15:
		patience_loss = 2
	elif average_difference >= 0.05:
		patience_loss = 1

	remaining_patience = maxi(0, remaining_patience - patience_loss)

	print("Patience lost: ", patience_loss)
	print("Remaining patience: ", remaining_patience)
func evaluate_price(item: Item, asking_price: int, remaining_money:int,budget_ratio:float) -> Dictionary:
	var personal_value: float = willingness_to_buy[item]
	var item_need : float = get_item_need(item)
	var price_ratio: float = float(asking_price) / personal_value
#
	#print("Available money: ", remaining_money)
	#print("Personal value: ", personal_value)
	#print("Asking price: ", asking_price)
	#print("Price ratio: ", price_ratio)
	
	if asking_price > remaining_money:
		print("NPC will refuse this item (not enough money)")
		var item_decision: Dictionary
		item_decision["decision"] = "refused"
		item_decision["price"] = 0
		return item_decision
	
	#NPC refuses item at this price
	if price_ratio > 1.3 and item_need <= 0.4:
		print("NPC will refuse this item")
		var item_decision: Dictionary
		item_decision["decision"] = "refused"
		item_decision["price"] = 0
		return item_decision
	#NPC will make counteroffer
	var haggle_threshold: float = 1.1

	if budget_ratio >= 0.75:
		haggle_threshold = .2
	elif budget_ratio >= 0.5:
		haggle_threshold = 1.05
	if price_ratio > haggle_threshold:
		print("NPC will haggle for this item")
		#make sure they can't counteroffer above my price, their personal value or their remaining money
		var frugality_modifier: float = lerpf(0.95, 0.65, float(current_NPC.frugality) / 100.0)
		var counter_offer: int = roundi((personal_value * frugality_modifier * 0.7) + (asking_price * 0.3))
		counter_offer = mini(mini(counter_offer, asking_price - 1), remaining_money)
		print("Frugality: ", current_NPC.frugality, " | Personal value: ", personal_value, " | Counteroffer: ", counter_offer)
		var item_decision: Dictionary
		item_decision["decision"] = "haggling"
		item_decision["price"] = counter_offer
		#NPC_haggle()
		return item_decision
	else:
		#NPC will accept tat this price
		print("NPC will accept this item")
		var item_decision: Dictionary
		item_decision["decision"] = "accepted"
		item_decision["price"] = asking_price
		return item_decision
func get_item_need(item: Item) -> float:
	if item.get_item_type() == "armor":
		return current_NPC.get_needs()[str(item.slot_worn() + "_armor")]
	else:
		return current_NPC.get_needs()[item.get_item_type()]
func NPC_haggle(final_offer:bool = false)->void:
	print("CALLED HAGGLE NPC")
	if remaining_patience <= 0 or final_offer:
		NPC_speak("shopping","finaloffer")
		print("FINAL OFFER!")
	else:
		NPC_speak("shopping","counteroffer")
	if !purchase_receipt.NPC_offer:
		purchase_receipt.NPC_haggle(accepted_items,haggling_items,refused_items)
func check_item_preferences(item: Item) -> String:
	#Refuse if it's meant for a class besides theirs
	if item.get_item_type() == "armor" or item.get_item_type() == "weapon":
		if not item.classes_that_use().has(current_NPC.char_class()):
			return "refused"
			
	#Check number of like and dislikes tags that match
	var matching_dislikes: int = 0
	var matching_likes: int = 0
	for tag in item.get_item_tags():
		if current_NPC.get_dislikes().has(tag):
			matching_dislikes += 1
		if current_NPC.get_likes().has(tag):
			matching_likes += 1

	if matching_dislikes >= 1:
		return "disliked"

	if matching_likes > 0:
		willingness_to_buy[item] = roundi(willingness_to_buy[item] * 1.1)

	return "accepted"
func finalize_purchase(success:bool=true)->void:
	print("Finalized purchase?")
	await_player_input(false)
	purchase_receipt.hide()
	
	if queued_dialogue == "":
		if success:
			NPC_speak("shopping","completepurchase")
		else:
			NPC_speak("shopping","incompletepurchase")
	else:
		NPC_speak(queued_dialogue)
	await DialogueManager.dialogue_ended
	print("dialogue ended")
	
	
	var items_to_NPC:Array
	var items_returned:Array
	for item in haggling_items.keys():
		accepted_items[item] = haggling_items[item]
	haggling_items.clear()
	
	for item in accepted_items.keys():
		PlayerManager.highest_sold_value(item,accepted_items[item])
		print(PlayerManager.highest_sold_value(item))
		current_NPC.add_to_inventory(item)
		if item.get_item_type() == "armor":
			var equipped_item: Item = current_NPC.get_equipped_armor(item.slot_worn())
			if equipped_item == null or item.get_durability() > equipped_item.get_durability():
				current_NPC.equip_item(item)
	
	#cleans up counter and plays SFX
	for node in %CounterItemHolder.get_children():
		if accepted_items.keys().has(node.get_item()):
			items_to_NPC.append(node)
		else:
			items_returned.append(node)
	if !items_to_NPC.is_empty():
		for node in items_to_NPC:
			var tween: Tween = create_tween()
			tween.set_parallel(true)
			tween.tween_property(node, "position:y", node.position.y - 130, 0.8)
			tween.tween_property(node, "modulate:a", 0.0, 0.6)
			tween.chain().tween_callback(node.queue_free)
		AudioManager.play_sfx(AudioManager.ITEM_PICKUP)
		await get_tree().create_timer(0.7).timeout
	if !items_returned.is_empty():
		for node in items_returned:
			%StockMenuContainer.add_item_to_inventory(node.get_item())
			var tween: Tween = create_tween()
			tween.set_parallel(true)
			tween.tween_property(node, "position:y", node.position.y + 130, 0.8)
			tween.tween_property(node, "modulate:a", 0.0, 0.6)
			tween.chain().tween_callback(node.queue_free)
		AudioManager.play_sfx(AudioManager.ITEM_PICKUP)
			
	StoreInfo.add_money(purchase_receipt.get_total())
	print("The store not has ", StoreInfo.money_in_chest.x, "g,", StoreInfo.money_in_chest.y, "s, ", StoreInfo.money_in_chest.z, "c")

	await NPC_leave()
	clean_up_purchase()
	continue_queue()
func place_item_on_counter(item:Item)->void:
	var new_node : Sprite2D = ScenePaths.ITEM_NODE_2D.instantiate()
	new_node.assign_item(item)
	new_node.mouse_hovered.connect(show_item_pricetag)
	new_node.mouse_unhovered.connect(hide_item_pricetag)
	new_node.dragging_item.connect(dragging_item_active)
	%CounterItemHolder.add_child(new_node)
	if adding_item:
		new_node.global_position = %CounterItemHolder.get_global_mouse_position()
		purchase_receipt.add_to_sale(item)
		%StockMenuContainer.remove_item_from_menu(item)
	else:
		#place in preselected spot (gonna be used when NPCs place items)
		return
	items_on_counter.append(item)
	#AudioManager.play_sfx(item.drop_sound())
	if (item.get_body_size() != current_NPC.get_body_size()) and item.get_body_size() != "any":
		NPC_speak("shopping",current_NPC.body_size_compare(item.get_body_size()))
	elif item.get_item_type() == "weapon" or item.get_item_type() == "armor":
		if !item.classes_that_use().has(current_NPC.char_class()):
			NPC_speak("shopping","wrongclass")
			pass
	
	return
func clean_up_purchase()->void:
	items_on_counter.clear()
	requested_items.clear()
	requested_tags.clear()
	purchase_receipt.toss_receipt()
	accepted_items.clear()
	haggling_items.clear()
	refused_items.clear()
	willingness_to_buy.clear()
	inventory_menu_locked = false
##---------- Inputs
func _input(event):
	if Input.is_action_just_pressed("cancel"):
		if adding_item:
			%CounterItemHolder.add_child(drag_preview)
			drag_preview.queue_free()
			adding_item = false
			$%StockMenuContainer.cancel_clicked()
			return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and (event.pressed or event.is_released()):
			if adding_item and allow_dropping:
				var item_being_dragged : Item = drag_preview.get_dragged_item()
				place_item_on_counter(item_being_dragged)
				adding_item = false
				drag_preview.queue_free()
func _on_ledgerbutton_pressed() -> void:
	if !inventory_menu_open and !inventory_menu_locked:
		inventory_menu_open = true
		%StockMenuContainer.activate_menu()
func _on_shopper_info_button_pressed() -> void:
	if shopper_info_showing:
		shopper_info_showing = false
		AudioManager.play_sfx(AudioManager.PAPER_MENU_CLOSE)
		shopper_info.hide()
	else:
		shopper_info_showing = true
		AudioManager.play_sfx(AudioManager.PAPER_MENU_OPEN)
		shopper_info.show()
func inventory_menu_is_open(on:bool)->void:
	if on:
		inventory_menu_open = true
		shopper_info.swap("horizontal")
	else:
		shopper_info.swap("vertical")
		inventory_menu_open = false
func swap_shopper_info(vertorhor:String)->void:
	if vertorhor == "vertical":
		shopper_info.swap("vertical")
	if vertorhor == "horizontal":
		shopper_info.swap("horizontal")
func hide_item_pricetag(item: Item) -> void:
	%PriceTagTimer.stop()
	price_tag_allowed = false
	if price_tag.item == item:
		price_tag.hide()
	else:
		price_tag.show_item(price_tag.item)
func show_item_pricetag(item: Item) -> void:
	%PriceTagTimer.stop()
	price_tag_allowed = true
	price_tag.item = item
	if !dragging_item:
		%PriceTagTimer.start()
func await_player_input(on:bool)->void:
	dialog_bubble.await_player_input(on)
func drag_item(item:PanelContainer)->void:
	print("receiving signal")
	drag_preview = ScenePaths.ITEM_DRAG_PREVIEW.instantiate()
	%CounterItemHolder.add_child(drag_preview)
	drag_preview.begin_dragging(item.item_reference())
	adding_item = true
	inventory_menu_open = false
	%StockMenuContainer.deactivate_menu()
		
## --------- Dialogue Helpers
func prefs(character:String, typeofpref:String, numberofprefs:int = 0, in_dialogue:bool = true)->String:
	var sentence : String = ""
	var tagslooking : Array = NPCManager.get_NPC(character).get_preference_tags(typeofpref)
	var bbcodestart: String
	if typeofpref == "weapon" or typeofpref == "likes":
		bbcodestart = "[color=dark_green]"
	elif typeofpref == "armor":
		bbcodestart = "[color=blue]"
	elif typeofpref == "dislikes":
		bbcodestart = "[color=red]"
	for tag in tagslooking:
		print("Looking at tag: ",tag)
	## numberofprefs = -1 will return a random tag
	## numberofprefs = 0 will return all of them
	if numberofprefs == 0:
		for i in range(tagslooking.size()):
			sentence += bbcodestart + tagslooking[i] + "[/color]"
			if i < tagslooking.size() - 1:
				if in_dialogue:
					sentence += " or "
				else:
					sentence += " , "
	if numberofprefs == -1:
		var randompick : int = randi_range(0,tagslooking.size()-1)
		sentence += bbcodestart + tagslooking[randompick] + "[/color]"
	return sentence
func get_request_text(item_type: String) -> String:
	var sentence: String = ""
	var bbcode: String = ""

	if item_type == "weapon" or item_type == "tags":
		bbcode = "[color=dark_green]"
	elif item_type == "armor":
		bbcode = "[color=blue]"

	if item_type == "tags":
		var tag_text: Array[String] = []
		for tag in requested_tags:
			tag_text.append(bbcode + tag.capitalize() + "[/color]")
		return " or ".join(tag_text)

	if item_type == "armor":
		var armor_requests: Array[String] = []
		for armor_request in requested_items:
			if armor_request["type"] == "armor":
				var armor_name: String = armor_request["subtype"].trim_suffix("_armor").replace("_", " ")
				armor_requests.append(bbcode + armor_name + " armor[/color]")
		return " and ".join(armor_requests)

	for request in requested_items:
		if request["type"] != item_type:
			continue

		match item_type:
			"weapon":
				if request["handling"] != "either" and request["handling"] != "":
					sentence += request["handling"].replace("_", "-") + " "

				if request["weapon_type"].is_empty():
					sentence += "weapon"
				else:
					for i in range(request["weapon_type"].size()):
						sentence += request["weapon_type"][i]
						if i < request["weapon_type"].size() - 2:
							sentence += ", "
						elif i < request["weapon_type"].size() - 1:
							sentence += " or "

				sentence = bbcode + sentence + "[/color]"

			_:
				sentence = item_type.replace("_", " ")

		return sentence

	return ""
func _on_price_tag_timer_timeout() -> void:
	price_tag.show_item(price_tag.item)
