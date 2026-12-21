extends Resource
class_name Dungeon_Room
var depth : int = 1
var difficulty : int = 1
var monster_pool : Array[Monster]
var trap_pool : Array[Trap]
var number_of_monsters : Dictionary[String,int]
var number_of_traps : Dictionary[Trap,int]
var monster_multiplyer : float = 0.1
var connected_to : Array[Dungeon_Room]
var adventurers : Array[NPC]
#region pseudocode
#Set number of monsters or traps present
#	Number of encounters based on growth rate, level of encounters based on difficulty
func set_room(r_depth:int,r_difficulty:int)->void:
	var level : int = round((r_depth + r_difficulty)/2)
	print("Room depth: ", r_depth)
	print("Room difficulty: ", r_difficulty)
	print("Calculated level: ", level)
	print("Monsters returned: ", DungeonManager.get_monsters(level))
	monster_pool = DungeonManager.get_monsters(level)
	if level != 1:
		monster_pool += DungeonManager.get_monsters(level-1)
	for monster in monster_pool:
		number_of_monsters[monster.monster_ID] = randi_range(16,20)
func select_monster()->Monster:
	return monster_pool[randi_range(0,monster_pool.size()-1)]
func connect_room(room:Dungeon_Room)->void:
	if !connected_to.has(room):
		connected_to.append(room)
	if !room.connected_to.has(self):
		room.connect_room(self)
func get_encounter(numberOfCrawlers:int)->Array[Monster]:
	var monster_cost_pool : int = numberOfCrawlers * difficulty
	var monsters_encountering : Array[Monster]
	print("Monster pool: ", number_of_monsters)
	print("Encounter budget: ", monster_cost_pool)
	while monster_cost_pool > 0:
		var available_monsters : Array[Monster] = []
		for monster in number_of_monsters:
			if number_of_monsters[monster] > 0 and DungeonManager.monster(monster).level <= monster_cost_pool:
				available_monsters.append(DungeonManager.monster(monster))
		if available_monsters.is_empty():
			break

		var selected_monster : Monster = available_monsters.pick_random()
		monsters_encountering.append(selected_monster.duplicate(true))
		monster_cost_pool -= selected_monster.level

	return monsters_encountering
	
func change_monster_count(monster:String,change:int)->void:
	number_of_monsters[monster] += change
