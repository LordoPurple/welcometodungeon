extends Node
var participants : Array[NPC]

func _ready() -> void:
	for npc in ScheduleManager.dungeon_diving():
		participants.append(npc)
