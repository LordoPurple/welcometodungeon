extends Node
var remaining_participants : Array[NPC]
var all_parties : Array[Party]
var current_crawlers : Array[NPC]
var crawlers_finished : Array[NPC]
var current_room : Dungeon_Room
var traveled_rooms : Array[Dungeon_Room]



func _ready() -> void:
	debug_tools()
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
	current_room = DungeonManager.get_room(0)
	traveled_rooms.append(current_room)
	encounter()
func encounter()->void:
	var enemies : Array[Monster] = current_room.get_encounter(current_crawlers.size())

	var room_encounter : Encounter = Encounter.new()
	room_encounter.encounter_done.connect(continue_crawl)
	room_encounter.kill_monster.connect(current_room.change_monster_count)
	room_encounter.start_battle(current_crawlers, enemies)
func continue_crawl(continuing:bool)->void:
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
	traveled_rooms.append(current_room)
	encounter()
func end_crawl(condition:String)->void:
	if condition == "victory":
		for crawler in current_crawlers:
			crawlers_finished.append(crawler)
			remaining_participants.erase(crawler)
		print("gj you won the crawl")
	else:
		for crawler in current_crawlers:
			crawlers_finished.append(crawler)
			remaining_participants.erase(crawler)
		print("CRAWL FAILURE")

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

func debug_tools()->void:
	var newparty : Party =  Party.new()
	newparty.set_name("The Testers")
	newparty.add_member(NPCManager.get_NPC("alric"))
	newparty.add_member(NPCManager.get_NPC("beatrice"))
	NPCManager.add_party(newparty)


# store movement events (between rooms)
# store encounter

#	enemies involved
#	stats of all involved
#	rolls and stat changes
