extends Node


var story_flags : Dictionary[String,bool] = {
	"tutorial_completed" : false,
	"met_alric" : false,
	"met_beatrice" : false
}

func check_flag(flag:String)->bool:
	return story_flags[flag]

func set_flag(flag:String,active:bool)->void:
	story_flags[flag] = active
