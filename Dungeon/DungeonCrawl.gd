extends Node
@onready var dungeon_size : int = 1
@onready var depths_unlocked : int = 1
@onready var difficulty : int = 1
@onready var growth_rate : float = 0.1

#room and the dept it's at
@onready var rooms:Dictionary[Dungeon_Room,int]
func generate_room()->void:
	var room : Dungeon_Room
	room.
