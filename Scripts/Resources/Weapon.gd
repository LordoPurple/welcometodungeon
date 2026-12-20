extends Item
class_name Weapon


@export var durability : int
@export var max_durability : int

@export var weapon_type : weaponTypes
enum weaponTypes {sword,hammer,axe,bow,crossbow,gun,}

@export var handling: handsNeeded
enum handsNeeded {one_handed,two_handed}
@export var damage : int
@export var weap_damage_type : damageType
enum damageType {slashing,piercing,blunt}
@export var statused : statsUsed
@export var damage_die: damageDice
@export var number_of_dice: int = 1
enum damageDice {d4 = 4, d6 =6,d8=8,d10 = 10,d12 = 12,d20 = 20}
enum statsUsed {strength,dexterity,intelligence}
@export var magic : Array[String]
@export var rarity : float

func stat_used()->String:
	return statsUsed.keys()[statused]

func attack_type()->String:
	return damageType.keys()[weap_damage_type]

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
