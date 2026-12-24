extends Node2D

var crawl_log:Array[Dictionary] = []
var crawlers:Array[NPC]
var room_coords : Dictionary[Dungeon_Room, Vector2i]
@onready var camera : Camera2D = %dungeon_camera
@onready var rooms : Dictionary[int, Dungeon_Room] = DungeonManager.rooms
var crawler_sprites : Dictionary
var monster_sprites : Dictionary 
var _sprites : Dictionary
func _ready() -> void:
	place_rooms()
func load_crawl_info(log:Array[Dictionary],npcs:Array[NPC])->void:

	crawl_log = log
	crawlers = npcs

func place_rooms() -> void:
	var source : TileSetAtlasSource = %DungeonRooms.tile_set.get_source(1)

	for room in DungeonManager.room_coords:
		var room_coord : Vector2i = DungeonManager.room_coords[room]

		for tile_index in range(source.get_tiles_count()):
			var tile_coord : Vector2i = source.get_tile_id(tile_index)
			var tile_data : TileData = source.get_tile_data(tile_coord, 0)

			if tile_data.get_custom_data("depth") == room.depth:
				%DungeonRooms.set_cell(room_coord, 1, tile_coord)
				break

func follow_log() -> void:
	#Spawn sprites adjacent to first room then move them in to first room
	var current_room : Dungeon_Room = crawl_log[0]["room"]
	var next_room : Dungeon_Room = current_room.connected_to[0]
	var direction : Vector2i = DungeonManager.room_coords[next_room] - DungeonManager.room_coords[current_room]
	var previous_room : Vector2i = DungeonManager.room_coords[current_room] - direction
	var spawn_position : Vector2 = %DungeonRooms.map_to_local(DungeonManager.room_coords[current_room] - direction)
	var crawler_count : int = 0
	for crawler in crawlers:
		var sprite : Node2D = ScenePaths.DUNGEON_SPRITE.instantiate()
		%sprites.add_child(sprite)
		sprite.position = spawn_position
		sprite.load_spritesheet(crawler.spritesheet)
		crawler_sprites[crawler] = sprite
		_sprites[crawler] = sprite
		sprite.play_anim("idle")
		crawler_count += 1
	camera.position = %DungeonRooms.map_to_local(DungeonManager.room_coords[current_room])
	
	print("BEGINNING CRAWL")
	var stop_test : bool = false
	for entry in crawl_log:
		if entry["type"] == "room" and !stop_test:
			var destination : Vector2i = DungeonManager.room_coords[entry["room"]]
			if destination != previous_room:
				direction = destination - previous_room
				await move_sprites(destination, Vector2(direction))
				previous_room = destination

		if entry["type"] == "encounter" and !stop_test:
			var destination : Vector2i = DungeonManager.room_coords[entry["room"]]
			if destination != previous_room:
				direction = destination - previous_room
				await move_sprites(destination, Vector2(direction))
				previous_room = destination

			await get_tree().create_timer(0.7).timeout
			var encounter_log : Array[Dictionary] = entry["events"]
			for event in encounter_log:
				if event["type"] == "start":
					for monster in event["monsters"]:
						var monster_spawn_position : Vector2 = %DungeonRooms.map_to_local(DungeonManager.room_coords[entry["room"]]) + Vector2(direction) * 60.0
						var sprite : Node2D = ScenePaths.DUNGEON_SPRITE.instantiate()
						%enemysprites.add_child(sprite)
						sprite.position = monster_spawn_position
						sprite.load_spritesheet(monster.spritesheet)
						monster_sprites[monster] = sprite
						_sprites[monster] = sprite
					reposition_battle(%enemysprites, Vector2(direction), DungeonManager.room_coords[entry["room"]], true)
					await get_tree().create_timer(1).timeout
				if event["type"] == "attack":
					var attacker : Resource = event["attacker"]

					for roll_index in event["roll"].size():
						_sprites[attacker].roll(event["roll"][roll_index])
						await get_tree().create_timer(0.7).timeout
						_sprites[attacker].play_anim("attack")
						await get_tree().create_timer(0.7).timeout

						for target_index in event["target"].size():
							var target : Resource = event["target"][target_index]
							var damage_index : int = roll_index * event["target"].size() + target_index
							var damage : int = event["damage"][damage_index]
							if event["armor_hit"].size() > damage_index:
								var armor_hit : Armor = event["armor_hit"][damage_index]
								var armor_blocked : int = event["armor_blocked"][damage_index]
								var armor_damaged : bool = event["armor_damaged"][damage_index]
								_sprites[target].damage(damage, armor_blocked, armor_hit, armor_damaged)
							else:
								_sprites[target].damage(damage)

							

						await get_tree().create_timer(1).timeout
				if event["type"] == "death":
					var dead_entity : Resource = event["entity"]
					var sprite : Node2D = _sprites[dead_entity]

					sprite.play_anim("dead")
					sprite.reparent(%dead_sprites)

					_sprites.erase(dead_entity)
					crawler_sprites.erase(dead_entity)
					monster_sprites.erase(dead_entity)
					
					
				#if event["type"] == "room":
	await get_tree().create_timer(3).timeout
	GameManager.change_scene("DUNGEON")
func move_sprites(destination:Vector2i, direction:Vector2) -> void:
	#orient them the correct positions before they travel
	var target_position : Vector2 = %DungeonRooms.map_to_local(destination)
	target_position = %DungeonRooms.map_to_local(destination) - direction.normalized() * 60.0
	print("Travel direction: ", direction)
	var positions : Node2D

	if abs(direction.x) > abs(direction.y):
		positions = %travel_positionsH
	else:
		positions = %travel_positionsV
	var spacing : float = positions.get_child(0).position.distance_to(positions.get_child(1).position)

	var crawler_count : int = 0
	for crawler in crawlers:
		if !crawler_sprites.has(crawler):
			crawler_count += 1
			continue

		var sprite_index : int = crawler_count

		if direction.x < 0 or direction.y > 0:
			sprite_index = crawlers.size() - 1 - crawler_count
		
		var offset : float = (sprite_index - (crawlers.size() - 1) / 2.0) * spacing
		var marker_offset : Vector2 = positions.get_child(0).position.direction_to(positions.get_child(1).position) * offset
		var target : Vector2 = target_position + marker_offset
		var sprite : Node2D = crawler_sprites[crawler]

		if direction.x > 0:
			sprite.flip(true)
		else:
			sprite.flip(false)
		sprite.play_anim("run")
		var tween : Tween = create_tween()
		tween.tween_property(sprite, "position", target, 1.0)

		if crawler == crawlers[0]:
			var camera_tween : Tween = create_tween()
			camera_tween.tween_property(camera, "position", target + Vector2(0, 40), 1.0)
		crawler_count += 1
	await get_tree().create_timer(1.0).timeout
	var camera_tween : Tween = create_tween()
	camera_tween.tween_property(camera, "position", %DungeonRooms.map_to_local(destination) + Vector2(0, 40), 0.5)
	await camera_tween.finished
	reposition_battle(%sprites,direction, destination)
func reposition_battle(sprite_node: Node2D,direction:Vector2, destination:Vector2i,opposite:bool = false) -> void:
	if direction.x > 0:
		%battle_positions.rotation_degrees = 90
	elif direction.x < 0:
		%battle_positions.rotation_degrees = -90
	elif direction.y > 0:
		%battle_positions.rotation_degrees = 180
	else:
		%battle_positions.rotation_degrees = 0

	var target_position : Vector2 = %DungeonRooms.map_to_local(destination)
	var crawler_count : int = 0
	var tween : Tween = create_tween()
	tween.set_parallel(true)
	for sprite in sprite_node.get_children():
		var marker : Marker2D = %battle_positions.get_child(crawler_count)
		var marker_offset : Vector2 = (marker.position - %battle_positions.position).rotated(%battle_positions.rotation)
		var target : Vector2 

		if opposite:
			target = target_position - marker_offset + direction.normalized() * 30.0
			sprite.flip(direction.x >= 0)
		else:
			target = target_position + marker_offset - direction.normalized() * 30.0
			sprite.flip(direction.x > 0)

		tween.tween_property(sprite, "position", target, 0.5)
		sprite.play_anim("run")
		crawler_count += 1
	await tween.finished
	for sprite in sprite_node.get_children():
		sprite.play_anim("idle")
