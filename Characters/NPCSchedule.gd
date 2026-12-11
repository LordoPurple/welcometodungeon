extends Resource
class_name NPCSchedule

@export var weekday : int
@export var activity : String
@export var location : String
@export var required_flag : String
@export var alternative_activity: String
@export var alternative_location : String

func planned_weekday()->int:
	return weekday
func planned_activity()->String:
	return activity
