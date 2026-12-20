extends Resource
class_name NPC


@export var NPC_Active : bool
#region Narrative Info
@export_group("Narrative Info")
@export var character_name:String
@export var character_ID:String
@export var body_size: bodySize
enum bodySize {tiny,small,medium,large}
@export var character_class : String
@export var species : String
#endregion
#region Preferences
@export_group("Preferences")
@export var preferred_weapons: Array[String]
@export var preferred_handling: weaponhandling
enum weaponhandling {either,one_handed,two_handed}
@export var preferred_armor:Array[String]
@export var abilities:Array[String]
@export var likes : Array[String]
@export var revealed_likes : Array[String]
@export var dislikes : Array[String]
@export var revealed_dislikes : Array[String]
@export var needs : Dictionary[String,float] = {
	"weapon" : 1,
	"head_armor" : 1,
	"chest_armor" : 1,
	"legs_armor" : 1,
	"feet_armor" : 1
}
@export var frugality : int #100 mega stingy, 0 will accept most offers
#endregion

@export_group("Stats")
@export var stats : Dictionary[String,int] = {
	"HP" : 5,
	"evasion" : 0,
	"damage" : 0,
	"number_of_attacks" : 1,
	"defense" : 0,
	"patience" : 0,
	"relationship" : 0,
	"strength" : 0,
	"dexterity" : 0,
	"wisdom" : 0,
	"intelligence" : 0
}
@export var relationships : Dictionary[String,int] = {
	"player" : 0
}
#region Equipment
@export_group("Equipment")
@export var equipped_weapon : Weapon
@export var equipped_offhand : Item
@export var equipped_armor : Dictionary[String,Armor] = {
	"head" : ItemRegistry.UNEQUIPPED_HELM,
	"chest" : ItemRegistry.UNEQUIPPED_CHEST,
	"legs" : ItemRegistry.UNEQUIPPED_LEGS,
	"feet" : ItemRegistry.UNEQUIPPED_FEET,
}
@export var inventory : Array[Item]
@export var money_on_hand : Vector3i
#endregion
#region Roleplay
@export_group("Roleplay")
@export var in_party : bool
@export var party_name: String = ""
@export var scheduling : Array[NPCSchedule]
@export var dialog : DialogueResource
@export var dialogue_progression: Dictionary[String, int] = {}
#endregion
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
#region Getters
func get_body_size()->String:
	return bodySize.keys()[body_size]
func body_size_compare(bodysizecomparing:String)->String:
	match get_body_size():
		"tiny":
			if bodysizecomparing == "tiny":
				return "fitting"
			else:
				return "toobig"
		"small":
			match bodysizecomparing:
				"tiny":
					return "toosmall"
				"small":
					return "fitting"
			return "toobig"
		"medium":
			match bodysizecomparing:
				"tiny":
					return "toosmall"
				"small":
					return "toosmall"
				"medium":
					return "fitting"
			
			return "toobig"
		"large":
			if bodysizecomparing == "large":
				return "fitting"
			else:
				return "toosmall"
			
	return "fitting"
func get_stat(stat_name: String) -> int:
	return stats.get(stat_name, 0)
func get_NPC_name()->String:
	return character_name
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
func get_preferred_handling()->String:
	return weaponhandling.keys()[preferred_handling]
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
func get_relationship(charname:String)->int:
	return relationships[charname]
func get_equipped_armor(body_slot:String)->Armor:
	return equipped_armor.get(body_slot, null)
func get_likes(revealed : String = "")->Array[String]:
	if revealed == "revealed":
		return revealed_likes
	else:
		return likes
func get_dislikes(revealed : String = "")->Array[String]:
	if revealed == "revealed":
		return revealed_dislikes
	else:
		return dislikes

#endregion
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
func change_relationship(charName: String, amount:int)->void:
	relationships[charName] += amount
func add_to_inventory(item:Item)->void:
	inventory.append(item)
func set_stats(stat_set:String)->void:
	if stat_set == "defense":
		var newdefensescore : int = 0
		var newevasionscore : int = 0
		for armorpiece in equipped_armor.keys():
			newdefensescore += equipped_armor[armorpiece].durability
			newevasionscore += equipped_armor[armorpiece].movement_freedom_bonus()
		stats["defense"] = newdefensescore
		stats["evasion"] = newevasionscore
		


func dialogue_progress(dialog:String)->int:
	if dialogue_progression.keys().has(dialog):
		return dialogue_progression[dialog]
	else:
		dialogue_progression[dialog] = 0
		return 0
func progress_dialogue_chain(chainName:String)->void:
	dialogue_progression[chainName] += 1
func equip_item(item:Item)->void:
	if item.get_item_type() == "armor":
		var texture_path : String = "res://Characters/" + character_ID + "/clothing/" + item.slot_worn() + "/" + item.get_item_ID() + "/" + item.get_color() + "/"
		print(texture_path)
		print(DirAccess.dir_exists_absolute(texture_path))
		var directory: DirAccess = DirAccess.open(texture_path)
		if directory == null:
			return

		directory.list_dir_begin()
		var file_name: String = directory.get_next()
		while file_name != "":
			print("Found file: ", file_name)
			if file_name.ends_with(".png"):
				var texture: Texture2D = load(texture_path + file_name)
				var body_part: String = file_name.get_slice("_", 0)
				match body_part:
					"chest":
						body_resource = texture
					"rightarm":
						right_arm_resource = texture
					"leftarm":
						left_arm_resource = texture
					"head":
						head_resource = texture
					"legs":
						legs_resource = texture
					"feet":
						feet_resource = texture

			file_name = directory.get_next()

		directory.list_dir_end()	
		set_stats("defense")
## ------------ Scheduling
func get_schedule()->NPCSchedule:
	return scheduling[ScheduleManager.get_current_date() - 1]
