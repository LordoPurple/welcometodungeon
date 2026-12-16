extends Resource
class_name Dungeon_Room
var depth : int = 1
var difficulty : int = 1
var monster_pool : Array[Monster]
var trap_pool : Array[Trap]
var number_of_monsters : Dictionary[Monster,int]
var number_of_traps : Dictionary[Trap,int]
var monster_multiplyer : float = 0.1

#region pseudocode
#Set number of monsters or traps present
#	Number of encounters based on growth rate, level of encounters based on difficulty
func set_room(r_depth:int,r_difficulty:int)->void:
	depth = r_depth
	difficulty = r_difficulty
	monster_pool = DungeonManager.monsters_by_level[difficulty]

func select_monster()->Monster:
	return monster_pool[randi_range(0,monster_pool.size()-1)]
