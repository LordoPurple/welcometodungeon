extends Node
@onready var dungeon_size : int = 1
@onready var depths_unlocked : int = 1
@onready var difficulty : int = 1
@onready var growth_rate : float = 0.1
@onready var rooms_unlocked : int = 1
@onready var depth_roomsamount : Dictionary [int,int]
@onready var rooms:Dictionary[int,Dungeon_Room]#room and the dept it's at
var room_coords : Dictionary[Dungeon_Room, Vector2i] = {}

var participants : Array[NPC]

func _ready() -> void:
	##This should only run once
	# Set how many rooms the depths will have
	var depth_counter : int = 5
	while depth_counter > 0:
		depth_roomsamount[depth_counter] = randi_range(16,20)
		depth_counter -= 1
	# set first room
	if rooms.is_empty():
		depth_roomsamount[1] = 3
		add_room(3)
		rooms_unlocked =  3
## ----------------- Room Creation
func generate_room(depth:int,dif:int,)->Dungeon_Room:
	var room : Dungeon_Room = Dungeon_Room.new()
	room.set_room(depth,dif)
	return room
func add_room(numberOfRooms:int) -> void:
	for counter in numberOfRooms:
		var room_counter : int = rooms.size()

		var depth_keys : Array = depth_roomsamount.keys()
		depth_keys.sort()

		for depth in depth_keys:
			var rooms_at_depth : int = depth_roomsamount[depth]

			if room_counter < rooms_at_depth:
				var room : Dungeon_Room = generate_room(depth, difficulty)
				rooms[rooms.size()] = room
				rooms[rooms.size()-1].connect_room(rooms[rooms.size()-2]) if rooms.size() > 1 else null
				assign_room_coords(rooms[rooms.size()-1])
				break

			room_counter -= rooms_at_depth
	
	print("Room coords: ",room_coords)
func get_room(roomNo:int)->Dungeon_Room:
	return rooms[roomNo]
func assign_room_coords(room : Dungeon_Room) -> void:
	if room.connected_to.is_empty():
		room_coords[room] = Vector2i.ZERO
		return

	var previous_room : Dungeon_Room = room.connected_to[0]
	var previous_coords : Vector2i = room_coords[previous_room]

	var directions : Array[Vector2i] = [
		Vector2i.UP,
		Vector2i.DOWN,
		Vector2i.LEFT,
		Vector2i.RIGHT
	]

	directions.shuffle()

	for direction in directions:
		var check_position : Vector2i = previous_coords + direction

		if !room_coords.values().has(check_position):
			room_coords[room] = check_position
			return
## ---------------- Start Crawl

#Level1Refs
const GOO_BOY = preload("uid://c5rwoojwt8pvl")
const REGULAR_RAT = preload("uid://cqaggiadx7u26")
#Level2Refs
const GOO_LAD = preload("uid://dwvaav1xnt8b5")



@onready var monsters_by_level:Dictionary[int,Array] = {
	1 : [GOO_BOY,REGULAR_RAT],
	2 : [GOO_LAD]
}
func monster(monsterID:String)->Monster:
	match monsterID:
		"goo_boy":
			return GOO_BOY
		"regular_rat":
			return REGULAR_RAT
	return null
func get_monsters(level:int) -> Array[Monster]:
	var monsterarray : Array[Monster] = []
	monsterarray.assign(monsters_by_level[level])
	return monsterarray
