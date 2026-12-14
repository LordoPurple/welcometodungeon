extends Node
var player_name:String
var personality:String = "bubbly"
var stats : Dictionary[String,int] = {
	"strength" : 1,
	"dexterity" : 1,
	"intelligence" : 1,
	"wisdom" : 1,
	"charisma" : 1
}
var item_estimates : Dictionary
func set_player_dialogue(dialogueNeeded: String)->void:
	return 
var player_dialogue_path = "res://Characters/_Player/PlayerDialog.dialogue"

func assign_player_name(newname:String)->void:
	player_name = newname

func playername()->String:
	return player_name
