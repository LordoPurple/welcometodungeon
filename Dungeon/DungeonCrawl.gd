extends Node
var remaining_participants : Array[NPC]
var all_parties : Array[Party]
var current_crawlers : Array[NPC]
var crawlers_finished : Array[NPC]
var current_room : Dungeon_Room
var traveled_rooms : Array[Dungeon_Room]
var current_encounter : Encounter
var crawl_log : Array[Dictionary] = []


func _ready() -> void:
	debug_add_party()
		#add NPCs for today's crawl
	if ScheduleManager.dungeon_divers().size() > 0:
		for npc in ScheduleManager.dungeon_divers():
			remaining_participants.append(npc)
		var allparticipants : Array[String]
		for participant in remaining_participants:
			allparticipants.append(participant.get_NPC_name())
		print("Participants this crawl: ", allparticipants)
		print(" ")
		load_crawlers()
	else:
		print("NO DIVERS TODAY")
			#see what traps/monsters they face
			#resolve encounter
			#repeat until either end is reached or they die
func load_crawlers()->void:
	if NPCManager.all_parties.size() > 0:
		for participant in remaining_participants:
			if participant.in_party:
				for party in NPCManager.all_parties:
					if party.party_name == participant.party_name:
						for member in party.get_members():
							if !current_crawlers.has(member):
								current_crawlers.append(member)
						if !all_parties.has(party):
							all_parties.append(party)
						break
	if NPCManager.all_parties.size() <= 0 or current_crawlers.is_empty():
		current_crawlers.append(remaining_participants[0])
	print("Crawlers Loaded: ", current_crawlers)
	start_crawl(current_crawlers)
func start_crawl(participating:Array[NPC])->void:
	crawl_log.clear()
	current_room = DungeonManager.get_room(0)
	crawl_event("room", current_room) 	# --- Replay Storage
	traveled_rooms.append(current_room)
	encounter()
func encounter()->void:
	var enemies : Array[Monster] = current_room.get_encounter(current_crawlers.size())

	current_encounter = Encounter.new()
	current_encounter.encounter_done.connect(continue_crawl)
	current_encounter.kill_monster.connect(current_room.change_monster_count)
	current_encounter.start_battle(current_crawlers, enemies)
func continue_crawl(continuing:bool)->void:
	crawl_event("encounter", current_room, current_encounter.encounter_log) 	# --- Replay Storage
	if continuing:
		var more_to_travel : bool = false
		var current_position : int = DungeonManager.rooms.values().find(current_room)

		for room in current_room.connected_to:
			if DungeonManager.rooms.values().find(room) > current_position:
				more_to_travel = true
		if !more_to_travel:
			end_crawl("victory")
		else:
			next_room()
	else:
		end_crawl("failure")
func next_room()->void:
	var current_position : int = DungeonManager.rooms.values().find(current_room)
	for room in current_room.connected_to:
		if DungeonManager.rooms.values().find(room) > current_position:
			current_room = room
			break
	crawl_event("room", current_room) 	# --- Replay Storage
	traveled_rooms.append(current_room)
	encounter()
func end_crawl(condition:String)->void:
	crawl_event("result", null, [], condition) 	# --- Replay Storage
	add_dungeon_listing(crawl_log.duplicate(),current_crawlers.duplicate())

	if condition == "victory":
		for crawler in current_crawlers:
			crawlers_finished.append(crawler)
			remaining_participants.erase(crawler)
		print("--- CRAWL SUCCESS ---")
		print("")
	elif condition == "failure":
		for crawler in current_crawlers:
			crawlers_finished.append(crawler)
			remaining_participants.erase(crawler)
		print("--- CRAWL FAILURE ---")
		print("")
	print_crawl_log()
	current_crawlers.clear()

	traveled_rooms.clear()
	var remainers : Array[String]
	if !remaining_participants.is_empty():
		for crawler in remaining_participants:
			remainers.append(crawler.get_NPC_name())
		print("Remaining participants: ",remainers)
		load_crawlers()
	else:
		print("-------CRAWLING IS OVER---------")
#func append_results()->void:
func add_dungeon_listing(log:Array[Dictionary],crawlers:Array[NPC])->void:
	var listing : Control = ScenePaths.DUNGEON_RESULTS_LISTING.instantiate()
	%Listings.add_child(listing)
	listing.attach_data(log,crawlers)

func crawl_event(type:String, room:Dungeon_Room = null, events:Array = [], result:String = "")->void:
	match type:
		"room":
			crawl_log.append({
				"type" : type,
				"room" : room
			})
		"encounter":
			crawl_log.append({
				"type" : type,
				"room" : room,
				"events" : events.duplicate()
			})
		"result":
			crawl_log.append({
				"type" : type,
				"result" : result
			})

## --------------- DEBUGGING
func print_crawl_log()->void:
	print("####### CRAWL LOG ##########")
	for event in crawl_log:
		print("EVENT: ", event["type"])

		if event["type"] == "room":
			print("Room: ", event["room"])

		elif event["type"] == "encounter":
			print("Room: ", event["room"])
			print("Encounter events: ", event["events"].size())
			for encounter_event in event["events"]:
				print("  ", encounter_event["type"])

		elif event["type"] == "result":
			print("Result: ", event["result"])

		print("-------------------")
	print("####### END ##########")
func debug_add_party()->void:
	var newparty : Party =  Party.new()
	newparty.set_name("The Dungeon Testers")
	newparty.add_member(NPCManager.get_NPC("alric"))
	newparty.add_member(NPCManager.get_NPC("beatrice"))
	#newparty.add_member(NPCManager.get_NPC("eikia"))
	NPCManager.add_party(newparty)
# store movement events (between rooms)
# store encounter
func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_T:
			GameManager.change_scene("DUNGEON_REPLAY")
#	enemies involved
#	stats of all involved
#	rolls and stat changes
