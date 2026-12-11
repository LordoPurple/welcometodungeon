extends Node
var store_floor_x : int 
var store_floor_y : int 


## ------------------------------ Item Storage
var money_in_chest: Vector3i
var itemInventory : Dictionary
var frontofstore : Array[Item]
var backofstore : Array[Item]
var furniturePlaced : Array
var furnitureInventory : Dictionary
var main_counter : Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	itemInventory["weapon"] = []
	itemInventory["armor"] = []
	
	furnitureInventory["counter"] = []
	furnitureInventory["shelf"] = []
	furnitureInventory["table"] = []
	debug_add_item_available()

func add_money(money_added:Vector3i)->void:
	money_in_chest += money_added
##-- Room Setup --##
func store_floor_size()->Vector2:
	return Vector2(store_floor_x,store_floor_y)
func save_floor_dimensions(floor_size:Vector2) -> void:
	store_floor_x = floor_size.x
	store_floor_y = floor_size.y
	#print("Floor size: " , store_floor_x , "," , store_floor_y)
	return
func assign_main_counter(counter:Node2D)->void:
	main_counter = counter
func place_furniture(item:Item,itemtype:String)->void:
	furniturePlaced.append(item)
	furnitureInventory[itemtype].erase(item)


func add_debug_item(item_id: String, category: String, item_name: String = "") -> void:
	var new_item : Item = ItemRegistry.get_item(item_id).duplicate(true)
	if item_name != "":
		new_item.assign_name(item_name)
	if new_item.get_item_type() == "furniture":
		furnitureInventory[category].append(new_item)
	else:
		itemInventory[category].append(new_item)
func debug_add_item_available() ->void:
	add_debug_item("LONGSWORD_IRON","weapon")
	add_debug_item("GAMBESON","armor")
	add_debug_item("GAMBESON","armor")
	add_debug_item("COUNTERTOP_DEFAULT", "counter", "Debbie")
	add_debug_item("SHELF_LONG", "shelf")
	add_debug_item("SHELF_LONG", "shelf")
	add_debug_item("SHELF_L", "shelf")
	add_debug_item("TABLE_LARGE", "table")
	add_debug_item("SHELF_DOUBLE_MEDIUM","shelf")
	
	add_debug_item("COUNTERTOP_DEFAULT", "counter", "Debbie")
	return

#func start_day()->void:
	
