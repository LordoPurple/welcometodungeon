extends Resource
class_name Item

@export var item_name : String
@export var item_type : itemType
@export var body_size : bodySize
enum bodySize {any,tiny,small,medium,large}
@export var classes : Array[usable_classes]
enum usable_classes {any,bard,cleric,paladin,ranger,rogue,warrior,warlock,wizard}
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
@export var item_drop_sound: AudioStream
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
func get_body_size()->String:
	return bodySize.keys()[body_size]
func drop_sound()->AudioStream:
	return item_drop_sound
func classes_that_use() -> Array[String]:
	var usable_classes_list: Array[String] = []
	for usable_class in classes:
		usable_classes_list.append(usable_classes.keys()[usable_class])
	return usable_classes_list
## Set Values
func assign_name(newname : String)->void:
	item_name = newname

func estimate_value() -> Dictionary:
	var item : Item = self
	var current_estimates : Dictionary = PlayerManager.item_estimates
	var smarts : int = PlayerManager.stats["intelligence"]
	if not current_estimates.has(item.get_item_ID()):
		current_estimates[item.get_item_ID()] = {
			"min_modifier": randf_range(0.1, 0.3),
			"max_modifier": randf_range(3.0, 5.0)
		}

	var true_value: int = ItemRegistry.convert_to_copper(item.get_true_value())

	var modifiers: Dictionary = current_estimates[item.get_item_ID()]

	var smarts_factor: float = (5.0 - clampf(float(smarts), 0.0, 5.0)) / 5.0

	var estimated_min: int = roundi(lerpf(1.0, modifiers["min_modifier"], smarts_factor) * true_value)
	var estimated_max: int = roundi(lerpf(1.0, modifiers["max_modifier"], smarts_factor) * true_value)

	return {
		"min": estimated_min,
		"max": estimated_max
	}
