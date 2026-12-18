extends Resource
class_name NPCSchedule

@export var visitingplayershop: bool = false
@export var going_to_dungeon: bool = false
@export var playvisitpurpose: String
@export var weekday : int
@export var dayactivity : String
@export var daylocation : String
@export var nightactivity : String
@export var nightlocation : String
@export var required_flag : String
@export var alternative_activity: String
@export var alternative_location : String

func planned_weekday()->int:
	return weekday
func planned_activity(nightorday:String)->String:
	if nightorday == "day":
		return dayactivity
	else:
		return nightactivity
func visiting_player()->bool:
	return visitingplayershop
func dungeon_diving()->bool:
	return going_to_dungeon
