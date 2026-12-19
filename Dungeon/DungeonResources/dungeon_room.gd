extends Resource
class_name Dungeon_Room
var depth : int = 1
var difficulty : int = 1
var monster_pool : Array[Monster]
var trap_pool : Array[Trap]
var number_of_monsters : Dictionary[Monster,int]
var number_of_traps : Dictionary[Trap,int]
var monster_multiplyer : float = 0.1
var connected_to : Array[Dungeon_Room]

#region pseudocode
#Set number of monsters or traps present
#	Number of encounters based on growth rate, level of encounters based on difficulty
func set_room(r_depth:int,r_difficulty:int)->void:
	var level : int = round((r_depth + r_difficulty)/2)
	print("level is: ", level)
	monster_pool = DungeonManager.get_monsters(level)
	if level != 1:
		monster_pool += DungeonManager.get_monsters(level-1)
func select_monster()->Monster:
	return monster_pool[randi_range(0,monster_pool.size()-1)]
func connect_room(room:Dungeon_Room)->void:
	if !connected_to.has(room):
		connected_to.append(room)
	if !room.connected_to.has(self):
		room.connect_room(self)
