extends Item
class_name Armor

@export var durability : int
@export var max_durability : int
@export var classes : Array[usable_classes]
enum usable_classes {bard,cleric,paladin,ranger,rogue,warrior,warlock,wizard}
var bard : String = "bard"
var cleric : String = "cleric"
var paladin : String = "paladin"
var ranger : String = "ranger"
var rogue : String = "rogue"
var warrior : String = "warrior"
var warlock : String = "warlock"
var wizard : String = "wizard"
@export var resistances : Array[String]
@export var move_freedom : movementFreedom
enum movementFreedom {comfortable,fitting,restrictive}
var restrictive : String = "restrictive"
var fitting : String = "fitting"
var comfortable : String = "comfortable"

@export var body_location : armor_slot_used
enum armor_slot_used {head,chest,legs,feet,accessory,naked}

@export var magic : Array[String]
@export var rarity : float
@export var color : String
@export var armor_body_size : bodySize
enum bodySize {all,tiny,small,medium,large}
var all : String = "all"
var tiny : String = "tiny"
var small : String = "small"
var medium : String = "medium"
var large : String = "large"

func slot_worn()->String:
	return armor_slot_used.keys()[body_location]
func body_size()->String:
	return bodySize.keys()[armor_body_size]
func movement_freedom()->String:
	return movementFreedom.keys()[move_freedom]
func get_durability()->int:
	return durability
func get_color()-> String:
	return color
func classes_that_use() -> Array[String]:
	var usable_classes_list: Array[String] = []
	for usable_class in classes:
		usable_classes_list.append(usable_classes.keys()[usable_class])
	return usable_classes_list
