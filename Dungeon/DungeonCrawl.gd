extends Node
var all_participants : Array[NPC]
var all_parties : Array[Party]
var current_crawlers : Array[NPC]
var current_room : Dungeon_Room
func _ready() -> void:
		#add NPCs for today's crawl
	for npc in ScheduleManager.dungeon_diving():
		all_participants.append(npc)
	load_crawlers()
	#set up first group
		#set participants current room
		#advance to next room
		#see what traps/monsters they face
		#resolve encounter
		#repeat until either end is reached or they die
func load_crawlers()->void:
	if NPCManager.all_parties.size() > 0:
		for participant in all_participants:
			if participant.in_party:
				for party in NPCManager.all_parties:
					if party.party_name == participant.party_name:
						for member in party:
							current_crawlers.append(member)
						break
	if NPCManager.all_parties.size() <= 0 or current_crawlers.is_empty():
		current_crawlers.append(all_participants[0])
		
func start_crawl(participating:Array[NPC])->void:
	current_room = DungeonManager.get_room(1)
