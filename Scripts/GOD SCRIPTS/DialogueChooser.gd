extends Node


func get_dialogue(charName: String, dialogueName: String, cueNo: int = -1) -> Dictionary:
	var dialogue_path: String = "res://Characters/" + charName + "/dialogues/" + dialogueName + "_" + charName + ".dialogue"
	var dialogue_resource: DialogueResource = load(dialogue_path)
	var dictionary_export: Dictionary
	var cue_name: String = ""
	var progression_No : int = NPCManager.get_NPC(charName).dialogue_progress(dialogueName)
	for cue in dialogue_resource.cues.keys():
		if cue.begins_with("_" + str(progression_No)):
			cue_name = cue
			break
	dictionary_export["resource"] = dialogue_resource
	dictionary_export["cue"] =  cue_name

	return dictionary_export
