extends Node


var story_flags : Dictionary[String,bool] = {
	"tutorial_completed" : false,
	"met_alric" : false,
	"met_beatrice" : false,
	"met_eikia" : false
}

func has_met(charname:String)->bool:
	for flag in story_flags.keys():
		if story_flags["met_" + charname] == true:
			print("We have met this character")
			return true
	print("We have not met this character")
	return false
func check_flag(flag:String)->bool:
	return story_flags[flag]

func set_flag(flag:String,active:bool)->void:
	story_flags[flag] = active
