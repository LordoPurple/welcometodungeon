extends Resource
class_name Item

@export var item_name : String
@export var item_type : itemType
@export var storage_location: storageLocation
enum storageLocation {storage,back_of_store,front_of_store}
var back_of_store:String = "back_of_store"
var front_of_store:String = "front_of_store"
var storage:String = "storage"
@export var est_value : Vector3i
@export var true_value : Vector3i
@export var price : Vector3i
var furniture : String = "furniture"
var weapon : String = "weapon"
var armor : String = "armor"
enum itemType {furniture, weapon, armor}
@export var tags : Array[String]
@export var grid_size : Vector2i = Vector2i(1,1)
@export var occupied_cells: Array[Vector2i] = [Vector2i(0, 0)]
@export var item_image : Texture2D
@export var item_ID : String
@export var item_3D_model : PackedScene
## Return values
func get_item_tags()->Array[String]:
	return tags
func get_item_type()->String:
	return itemType.keys()[item_type]
func get_item_name()->String:
	return item_name
func get_item_ID()->String:
	return item_ID
func get_item_image()->Texture2D:
	return item_image
func get_occupied_cells()->Array[Vector2i]:
	return occupied_cells
func item_grid_size()->Vector2i:
	return grid_size
func get_model_scene() -> PackedScene:
	return item_3D_model
func get_est_value()->Vector3i:
	return est_value
func get_true_value()->Vector3i:
	return true_value
## Set Values
func assign_name(newname : String)->void:
	item_name = newname
