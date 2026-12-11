extends Resource
class_name NPC
const UNEQUIPPED = preload("uid://cpa3m3c7cw8ff")

##--------------------------##
@export var NPC_Active : bool
@export_group("Narrative Info")
@export var character_name:String
@export var character_ID:String
@export var body_type: bodyType
var all : String = "all"
var tiny : String = "tiny"
var small : String = "small"
var mmedium : String = "medium"
var large : String = "large"
enum bodyType {all,tiny,small,medium,large}
@export var character_class : String
@export var species : String
@export_group("Preferences")
@export var preferred_weapons: Array[String]
@export var preferred_armor:Array[String]
@export var abilities:Array[String]
@export var likes : Array[String]
@export var dislikes : Array[String]
@export var needs : Dictionary[String,float] = {
	"weapon" : 1,
	"head_armor" : 1,
	"chest_armor" : 1,
	"legs_armor" : 1,
	"feet_armor" : 1
}
@export_group("Stats")
@export var stats : Dictionary[String,int] = {
	"HP" : 5,
	"Evasion" : 0,
	"Damage" : 0,
	"Defense" : 0,
	"Patience" : 0,
	"Relationship" : 0,
	"Strength" : 0,
	"Dexterity" : 0,
	"Wisdom" : 0,
	"Intelligence" : 0
}
@export_group("Equipment")
@export var equipped_weapon : Weapon
@export var equipped_offhand : Item
@export var equipped_armor : Dictionary[String,Armor] = {
	"Head" : UNEQUIPPED,
	"Chest" : UNEQUIPPED,
	"Arms" : UNEQUIPPED,
	"Legs" : UNEQUIPPED,
	"Feet" : UNEQUIPPED,
}
@export var money_on_hand : Vector3i
@export var scheduling : Array[NPCSchedule]
@export var dialog : DialogueResource

#region Body Assignments
@export_group("Hat")
@export var hat_resource:Texture2D
@export var hat_position:Vector2
@export_group("Head")
@export var head_resource:Texture2D
@export var head_position:Vector2
@export_group("Eyes")
@export var eyes_resource:Texture2D
@export var eyes_position:Vector2
@export_group("Body")
@export var body_resource:Texture2D
@export var body_position:Vector2
@export_group("Left Arm")
@export var left_arm_resource:Texture2D
@export var left_arm_position:Vector2
@export_group("Right Arm")
@export var right_arm_resource:Texture2D
@export var right_arm_position:Vector2
@export_group("Legs")
@export var legs_resource:Texture2D
@export var legs_position:Vector2
@export_group("Feet")
@export var feet_resource : Texture2D
@export var feet_position : Vector2
@export_group("Held Item")
@export var held_resource : Texture2D
@export var held_position : Vector2
@export var held_rotation : float
@export var held_scale : Vector2
#endregion

func char_name()->String:
	return character_name
func check_needs()->void:
	#Item need = percentage they need it (scale of 0 to 1)
	if equipped_weapon.get_item_ID() != "unarmed":
		needs["weapon"] = 1 - equipped_weapon.get_durability()/equipped_weapon.get_max_durability()
	if equipped_armor["Head"].get_item_ID() != "naked":
		needs["head_armor"] = 1 - equipped_armor["Head"].get_durability()/ equipped_armor["Head"].get_max_durability()
	if equipped_armor["Chest"].get_item_ID() != "naked":	
		needs["chest_armor"] = 1 - equipped_armor["Chest"].get_durability()/ equipped_armor["Chest"].get_max_durability()
	if equipped_armor["Arms"].get_item_ID() != "naked":	
		needs["arms_armor"] = 1 - equipped_armor["Arms"].get_durability()/ equipped_armor["Arms"].get_max_durability()
	if equipped_armor["Legs"].get_item_ID() != "naked":	
		needs["legs_armor"] = 1 - equipped_armor["Legs"].get_durability()/ equipped_armor["Legs"].get_max_durability()
	if equipped_armor["Feet"].get_item_ID() != "naked":
		needs["feet_armor"] = 1 - equipped_armor["Feet"].get_durability()/ equipped_armor["Feet"].get_max_durability()
func get_money_held()->Vector3i:
	return money_on_hand
func get_needs()->Dictionary:
	return needs
func get_preference_tags(type:String)->Array:
	var preferred_things: Array = []
	if type == "weapon":
		preferred_things = preferred_weapons
	elif type == "armor":
		preferred_things = preferred_armor
	elif type == "likes":
		preferred_things = likes
	elif type == "dislikes":
		preferred_things = dislikes
	return preferred_things
func get_dialogue()->DialogueResource:
	return dialog
func get_schedule()->NPCSchedule:
	return scheduling[ScheduleManager.get_current_date() - 1]
func get_position(bodypart:String)->Vector2:
	match bodypart:
		"hat":
			return hat_position
		"head":
			return head_position
		"eyes":
			return eyes_position
		"body":
			return body_position
		"leftarm":
			return left_arm_position
		"rightarm":
			return right_arm_position
		"legs":
			return legs_position
		"feet":
			return feet_position
		"held":
			return held_position
	return Vector2(0,0)
func get_held_scale()->Vector2:
	return held_scale
func get_held_rotation()->float:
	return held_rotation
func get_ID()->String:
	return character_ID
func get_texture(bodypart:String)->Texture2D:
	match bodypart:
		"hat":
			return hat_resource
		"head":
			return head_resource
		"eyes":
			return eyes_resource
		"body":
			return body_resource
		"leftarm":
			return left_arm_resource
		"rightarm":
			return right_arm_resource
		"legs":
			return legs_resource
		"feet":
			return feet_resource
		"held":
			return held_resource
	return
