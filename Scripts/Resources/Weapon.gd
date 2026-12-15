extends Item
class_name Weapon


@export var durability : int
@export var max_durability : int
@export var classes : Array[usable_classes]
@export var weapon_type : weaponTypes
enum weaponTypes {sword,hammer,axe,bow,crossbow,gun,}
enum usable_classes {bard,cleric,paladin,ranger,rogue,warrior,warlock,wizard}
@export var handling: handsNeeded
enum handsNeeded {one_handed,two_handed}
@export var damage : int
@export var weap_damage_type : Array[damageType]
enum damageType {slashing,piercing,blunt}
var slashing : String = "restrictive"
var piercing : String = "fitting"
var blunt : String = "comfortable"
@export var magic : Array[String]
@export var rarity : float


func classes_that_use() -> Array[String]:
	var usable_classes_list: Array[String] = []
	for usable_class in classes:
		usable_classes_list.append(usable_classes.keys()[usable_class])
	return usable_classes_list

func damage_types()->Array[String]:
	var damage_types : Array[String]
	for type in weap_damage_type:
		damage_types.append(damageType.keys()[type])
	return damage_types
func get_weapon_type()->String:
	return weaponTypes.keys()[weapon_type]
func weapon_handling()->String:
	return handsNeeded.keys()[handling]
func get_durability()->int:
	return durability
func get_max_durability()->int:
	return max_durability
