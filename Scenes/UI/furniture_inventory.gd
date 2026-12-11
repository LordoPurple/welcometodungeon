extends Control

var furniture_inventory : Dictionary
var currently_dragging : bool = false
var currently_explored_stack : PanelContainer
var currently_selected_icon : PanelContainer
signal item_dragging(item)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	populate_inventory_menu()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
#

func populate_inventory_menu() ->void:
	for furniture_type in StoreInfo.furnitureInventory.keys():
		#print("Checking furniture type: ", furniture_type)
		if !furniture_inventory.has(furniture_type):
			#print("Adding furniture type: ", furniture_type)
			#print("-------------")
			furniture_inventory[furniture_type] = []
		for specific_item in StoreInfo.furnitureInventory[furniture_type]:
			#print("Checking specific item: ", specific_item.get_item_name())
			if !furniture_inventory[furniture_type].has(specific_item):
				#print("Adding ", specific_item.get_item_name(), " to inventory")
				##So this will add all items of 1 type to this dictionary entry (so all counters will be in "counter")
				furniture_inventory[furniture_type].append(specific_item)
			else:
				continue
		##Creates Stack icons for item types we have multiple of
	for item in furniture_inventory.keys(): ##counter, in this case
		if furniture_inventory[item].size() > 1:
			var itemstackicon : PanelContainer = ItemRegistry.INVENTORY_STACK_ICON.duplicate().instantiate()
			itemstackicon.assign_items(furniture_inventory[item],furniture_inventory[item].size())
			itemstackicon.item_left_clicked.connect(_on_item_clicked)
			#print("Adding a stack for ",furniture_inventory[item][0].get_furniture_type())
			%InventorySelection.add_child(itemstackicon)
		else:
			var itemicon : PanelContainer = ItemRegistry.INVENTORY_ICON.duplicate().instantiate()
			itemicon.assign_item(furniture_inventory[item][0])
			itemicon.item_left_clicked.connect(_on_item_clicked)
			%InventorySelection.add_child(itemicon)
func _on_item_clicked(icon) -> void:
	##Kills the popup when item clicked
	if %InventoryPopupSelection.get_child_count() > 0:
		for child in %InventoryPopupSelection.get_children():
			child.queue_free()
	var itemType : String = icon.get_item_type()
	#print("ITEM TYPE: ", itemType)
	if icon.is_stack():
		print("Making a stack of ", itemType)
		for furniture_piece in StoreInfo.furnitureInventory[itemType]:
			print("Item in stack: ", furniture_piece.get_item_name())
			var itemicon : PanelContainer = ItemRegistry.INVENTORY_ICON.duplicate().instantiate()
			itemicon.assign_item(furniture_piece)
			#print("Item should be ",furniture_inventory[item][0].get_item_ID(), " and should have " ,furniture_inventory[item].size())
			itemicon.item_left_clicked.connect(_on_item_clicked)
			%InventoryPopupSelection.add_child(itemicon)
		##The stack who owns the items in the popup thats open
		currently_explored_stack = icon
		%PopupWindow.visible = true
		%PopupWindow.position = icon.global_position + Vector2(0,-100)
	else:
		item_dragging.emit(icon)
		currently_selected_icon = icon
		currently_dragging = true
		if currently_explored_stack:
			currently_explored_stack.change_count(-1)
		%PopupWindow.visible = false
func remove_item_from_menu(item:Item)->void:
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
