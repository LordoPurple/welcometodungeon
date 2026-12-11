extends Item
class_name Furniture

@export var furniture_type : furnitureType
@export var standing_location_coords : Array[Vector2]
var placed_location: Vector2i
var placed_rotation: float
var counter : String = "counter"
var shelf : String = "shelf"
var table : String = "table"
enum furnitureType {counter, shelf, table}

@export var items_stored : Dictionary[Item,Vector2]
func save_location(location:Vector2i,node_rotation:float)->void:
	placed_location = location
	placed_rotation = node_rotation
func get_location()->Vector2i:
	return placed_location
func get_rotation()->float:
	return placed_rotation
func get_standing_spots()->Array[Vector2]:
	var spot_array : Array[Vector2]
	for spot in standing_location_coords:
		var spot_translated_to_tiles = spot * 32
		spot_array.append(spot_translated_to_tiles)
	return spot_array
func get_furniture_type()->String:
	return furnitureType.keys()[furniture_type]
