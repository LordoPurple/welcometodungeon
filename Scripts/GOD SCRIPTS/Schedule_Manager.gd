extends Node

enum Weekday {firstday,seconday,peakrise,peakfall,fairday,revelday,glomday}
var firstday : String = "Firstday"
var seconday : String = "Seconday"
var Peakrise : String = "Peakrise"
var peakfall : String = "Peakfall"
var fairday : String = "Fairday"
var revelday : String = "Revelday"
var glomday : String = "Glomday"

var current_day : Weekday = Weekday.firstday
var current_date : int = 1
func get_current_day()->String:
	return Weekday.keys()[current_day]
func get_current_date()->int:
	return current_date
func advance_weekday()->void:
	current_day = (current_day + 1) % 7
	current_date += 1
	if current_date > 30:
		current_date = 1

func player_shop_visitors()->Array[NPC]:
	var visiting_NPCs: Array[NPC]
	for NPC in NPCManager.all_NPCs().values():
		if NPC.get_schedule().visiting_player():
			visiting_NPCs.append(NPC)
	return visiting_NPCs
func dungeon_divers()->Array[NPC]:
	var diving_NPCs: Array[NPC]
	for NPC in NPCManager.all_NPCs().values():
		if NPC.get_schedule().dungeon_diving():
			diving_NPCs.append(NPC)
	return diving_NPCs
