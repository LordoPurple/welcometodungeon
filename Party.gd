extends RefCounted
class_name Party

var party_name: String = ""
var party_members: Array[NPC]

func set_name(newname:String)->void:
	party_name = newname
func get_name()->String:
	return party_name
func add_member(npc:NPC)->void:
	party_members.append(npc)
