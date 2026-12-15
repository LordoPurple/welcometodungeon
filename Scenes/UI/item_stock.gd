extends Control

var item_inventory : Dictionary
var currently_dragging : bool = false
var currently_explored_stack : PanelContainer
var currently_selected_icon : PanelContainer
signal stock_dragging(item)
var section_browsing : String = "all"
var menu_tween : Tween
signal opening_menu
signal closing_menu
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	populate_inventory()
	populate_inventory_menu()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
#

func populate_inventory() ->void:
	for item_type in StoreInfo.itemInventory.keys():
		print("Checking item type: ", item_type)
		if !item_inventory.has(item_type):
			print("Adding item type: ", item_type)
			print("-------------")
			item_inventory[item_type] = []
		for specific_item in StoreInfo.itemInventory[item_type]:
			print("Checking specific item: ", specific_item.get_item_name())
			if !item_inventory[item_type].has(specific_item):
				print("Adding ", specific_item.get_item_name(), " to inventory")
				##So this will add all items of 1 type to this dictionary entry (so all counters will be in "counter")
				item_inventory[item_type].append(specific_item)
			else:
				continue
func populate_inventory_menu(item_type_selected : String = "all")->void:
	if %InventorySelection.get_child_count() > 0:
		for child in %InventorySelection.get_children():
			child.queue_free()
		##Creates Stack icons for item types we have multiple of
	for item_type in item_inventory.keys(): ##keys are currently weapon and armor
		if item_type_selected == "all" or item_type == item_type_selected:
			if item_inventory[item_type].size() > 1:
				var itemstackicon : PanelContainer = ItemRegistry.INVENTORY_STACK_ICON.duplicate().instantiate()
				itemstackicon.assign_items(item_inventory[item_type],item_inventory[item_type].size())
				itemstackicon.item_left_clicked.connect(_on_item_clicked)
				#print("Adding a stack for ",furniture_inventory[item][0].get_furniture_type())
				%InventorySelection.add_child(itemstackicon)
			elif item_inventory[item_type].size() == 1:
				var itemicon : PanelContainer = ItemRegistry.INVENTORY_ICON.duplicate().instantiate()
				itemicon.assign_item(item_inventory[item_type][0])
				itemicon.item_left_clicked.connect(_on_item_clicked)
				%InventorySelection.add_child(itemicon)
		else:
			continue


func _on_item_clicked(icon) -> void:
	#Kills the popup when item clicked
	if %InventoryPopupSelection.get_child_count() > 0:
		for child in %InventoryPopupSelection.get_children():
			child.queue_free()
	
	var itemType : String = icon.get_item_type()
	if icon.is_stack():
		print("Showing a stack of ", itemType)
		for item in StoreInfo.itemInventory[itemType]:
			print("Item in stack: ", item.get_item_name())
			var itemicon : PanelContainer = ItemRegistry.INVENTORY_ICON.duplicate().instantiate()
			itemicon.assign_item(item)
			itemicon.item_left_clicked.connect(_on_item_clicked)
			%InventoryPopupSelection.add_child(itemicon)
		#The stack who owns the items in the popup thats open
		currently_explored_stack = icon
		%PopupWindow.visible = true
		%PopupWindow.position = icon.global_position + Vector2(0,-100)
	else:
		print("sending signal")
		print(icon is PanelContainer)
		stock_dragging.emit(icon)
		currently_selected_icon = icon
		currently_dragging = true
		if currently_explored_stack:
			currently_explored_stack.change_count(-1)
		%PopupWindow.visible = false
func cancel_clicked()->void:
	if currently_explored_stack:
		currently_explored_stack.change_count(1)
func remove_item_from_menu(item:Item)->void:
	var item_type: String = item.get_item_type()
	item_inventory[item_type].erase(item)
	StoreInfo.itemInventory[item_type].erase(item)
	print("Time to remove ", item, " otherwise known as ", item.get_item_name())
	if currently_explored_stack:
		print("Removing from stack")
		currently_explored_stack.remove_from_stack(item)
		if currently_explored_stack.get_items().size() == 1:
			change_icon(currently_explored_stack, "single")
			currently_explored_stack = null
	else:
		currently_selected_icon.queue_free()
		currently_selected_icon = null
		
	currently_explored_stack = null
	currently_dragging = false
func add_item_to_inventory(item:Item)->void:
	var item_type: String = item.get_item_type()
	item_inventory[item_type].append(item)
	StoreInfo.itemInventory[item_type].append(item)
	item_inventory.clear()
	populate_inventory()
	populate_inventory_menu()
func cancel_drag()->void:
	currently_dragging = false
	if currently_explored_stack:
		currently_explored_stack.change_count(+1)
	currently_explored_stack = null
func change_icon(affected_icon:PanelContainer,target_type:String = "stack")->void:
	if target_type == "single":
		if affected_icon.is_stack():
			var new_icon : PanelContainer = ItemRegistry.INVENTORY_ICON.duplicate().instantiate()
			new_icon.assign_item(affected_icon.get_item())
			affected_icon.remove_from_stack(affected_icon.get_item())
			affected_icon.queue_free()
			%InventorySelection.add_child(new_icon)
			new_icon.item_left_clicked.connect(_on_item_clicked)
			
		
	return
func activate_menu() -> void:
	opening_menu.emit()
	show()
	menu_tween = create_tween()
	menu_tween.tween_property(self, "position:y", 206,0.3)
	AudioManager.play_sfx(AudioManager.BOOK_OPEN)
func deactivate_menu() -> void:
	closing_menu.emit()
	menu_tween = create_tween()
	menu_tween.tween_property(self, "position:y", 455,0.3)
	await menu_tween.finished
	AudioManager.play_sfx(AudioManager.BOOK_CLOSE)
	hide()


func _on_weapons_button_pressed() -> void:
	populate_inventory_menu("weapon")
func _on_armor_button_pressed() -> void:
	populate_inventory_menu("armor")
func _on_all_button_pressed() -> void:
	populate_inventory_menu("all")


func _on_close_menu_button_pressed() -> void:
	deactivate_menu()
	closing_menu.emit()
