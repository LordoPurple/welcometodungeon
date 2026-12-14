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
var highest_sold_values : Dictionary
func set_player_dialogue(dialogueNeeded: String)->void:
	return 
var player_dialogue_path = "res://Characters/_Player/PlayerDialog.dialogue"

func assign_player_name(newname:String)->void:
	player_name = newname

func playername()->String:
	return player_name

func highest_sold_value(item:Item,value:int = 0)->int:
	if !highest_sold_values.has(item.get_item_ID()):
		highest_sold_values[item.get_item_ID()] = 0
	if value > highest_sold_values[item.get_item_ID()]:
		highest_sold_values[item.get_item_ID()] = value
	return highest_sold_values[item.get_item_ID()]
