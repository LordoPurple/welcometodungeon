extends Node
@onready var dungeon_size : int = 1
@onready var depths_unlocked : int = 1
@onready var difficulty : int = 1
@onready var growth_rate : float = 0.1
@onready var rooms_unlocked : int = 1
@onready var depth_roomsamount : Dictionary [int,int]
#room and the dept it's at
@onready var rooms:Dictionary[int,Dungeon_Room]

func _ready() -> void:
	# Set how many rooms the depths will have
	var depth_counter : int = 5
	while depth_counter > 0:
		depth_roomsamount[depth_counter] = randi_range(16,20)
		depth_counter -= 1
	# set first room
	if rooms.is_empty():
		depth_roomsamount[1] = 1
		rooms[1] = generate_room(1,1)
func generate_room(depth:int,dif:int,)->Dungeon_Room:
	var room : Dungeon_Room = Dungeon_Room.new()
	room.set_room(depth,dif)
	return room
func add_room() -> void:
	var room_counter : int = rooms.size()
	for depth in depth_roomsamount.keys():
		var rooms_at_depth : int = depth_roomsamount[depth]
		if room_counter < rooms_at_depth:
			var room : Dungeon_Room = generate_room(depth, difficulty)
			rooms[rooms.size()] = room
			rooms[rooms.size()].connect_room(rooms[rooms.size()-1])
			return
		room_counter -= rooms_at_depth



#Level1Refs
const GOO_BOY = preload("uid://c5rwoojwt8pvl")
const REGULAR_RAT = preload("uid://cqaggiadx7u26")

@onready var monsters_by_level:Dictionary[int,Array] = {
	1 : [GOO_BOY,REGULAR_RAT]
}
func get_monsters(level:int) -> Array[Monster]:
	var monsterarray : Array[Monster] = []
	monsterarray.assign(monsters_by_level[level])
	return monsterarray
