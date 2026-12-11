extends Node


##ALL NPC RESOURCE REFS
const ALRIC_INFO = preload("res://Characters/Alric/AlricInfo.tres")
const BEATRICE_INFO = preload("uid://c5b2vjxj15ijl")
const EIKIA_INFO = preload("uid://ctso53467ye4a")

var _all_NPCs : Dictionary[String,NPC] = {
		"alric" = ALRIC_INFO,
		"beatrice" = BEATRICE_INFO,
		"eikia" = EIKIA_INFO

	}
func all_NPCs() -> Dictionary:
	return _all_NPCs
func get_NPC(char_ID: String)->NPC:
	var char_resource : NPC
	char_resource = _all_NPCs[char_ID]
	return char_resource
