extends Resource
class_name Dungeon_Room
var difficulty : int = 1
var monsters_present : Array[Monster]
var traps_present : Array
var number_of_monsters : Dictionary[Monster,int]
var monster_multiplyer : float = 0.1

#region pseudocode
#Set number of monsters or traps present
#	Number of encounters based on growth rate, level of encounters based on difficulty
#
