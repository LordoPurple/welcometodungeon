extends RefCounted
class_name Encounter

var adventurers : Array[NPC]
var monsters : Array[Monster]
var initiative : Dictionary = {} # who got what roll
var turn_order : Array # stores the initivative roll
var taken_turn : Array[Resource] # whos had a turn already
var current_turn: int = 0
var current_combatant : Resource

var encounter_log : Array[Dictionary] = []
signal kill_monster(monster:String,change:int)
signal encounter_done(continuecrawl:bool)
func start_battle(crawlers:Array[NPC], baddies:Array[Monster])->void:
	adventurers = crawlers.duplicate()
	monsters = baddies.duplicate(true)
	print("-----Battle BEGIN-----")
	roll_initiative()
	next_turn()
	return
	
func next_turn()->void:
	for turn_holder in initiative.keys():
		if !taken_turn.has(turn_holder) and initiative[turn_holder] == turn_order[current_turn]:
				current_combatant = turn_holder
				print("TURN: ", current_combatant.get_NPC_name())
				taken_turn.append(turn_holder)
				break
	take_turn()

func take_turn()->void:
	var target : Resource
	## ---- REPLAY OUTPUT DATA ---- ##
	var attacker : Resource
	var target_copy : Resource
	var targets : Array[Resource] = []
	var rolls : Array[int] = []
	var damages : Array[int] = []
	var deaths : Array[Resource] = []
	var attack_name:String
	## ---------------------------- ##
	if current_combatant is Monster:
		if amount_alive("adventurer") <= 0:
			print("ADVENTURERS DEAD")
			end_encounter("lose")
			return
		else:
			attacker = current_combatant.duplicate(true)
			var attack : MonsterAttack = current_combatant.attacks[randi_range(0,current_combatant.attacks.size()-1)]
			attack_name = attack.attack_name	# --- Replay Storage
			var already_targeted : Array[NPC]
			var attacks_used : int = 0
			for targetno in attack.number_of_targets:
				if attacks_used >= amount_alive("adventurer"):
					break
				target = adventurers[randi_range(0,adventurers.size()-1)]
				print(current_combatant.monster_name," attacking ", target.character_name)
				while already_targeted.has(target):
					target = adventurers[randi_range(0,adventurers.size()-1)]
				already_targeted.append(target)
				for number in attack.number_of_attacks:
					target_copy = target.duplicate(true)# --- Replay Storage
					targets.append(target_copy)	# --- Replay Storage
					var damage : int = 0
					var roll : int = current_combatant.attack_bonus + randi_range(1,20)
					rolls.append(roll)		# --- Replay Storage
					print("Attack roll: ", roll)
					for attacks in attack.number_of_dice:
						damage += randi_range(1,attack.damage_die)
					var targeted_body_armor: Armor
					match randi_range(1,4):
							1:
								targeted_body_armor = target.equipped_armor["head"]
							2:
								targeted_body_armor = target.equipped_armor["chest"]

							3:
								targeted_body_armor = target.equipped_armor["legs"]
							4:
								targeted_body_armor = target.equipped_armor["feet"]
					if roll >= target.stats["evasion"]:
						if targeted_body_armor.resistances.has(attack.attack_type):
							damage = int(damage/2)
						damage -= targeted_body_armor.durability
						if damage <= 0:
							damage = 0
						if randi_range(1,4) == 1 and damage > 0:
							targeted_body_armor.durability -= 1
						print("Damage to ",targeted_body_armor.slot_worn(), " " ,targeted_body_armor.item_name," : ", damage)
						target.stats["HP"] -= damage
						print("Target HP: ", target.stats["HP"])
						print("---")
						damages.append(damage)	# --- Replay Storage
						if target.stats["HP"] <= 0 and initiative.has(target):
							var dead_position : int = turn_order.find(initiative[target])
							turn_order.remove_at(dead_position)
							initiative.erase(target)
							adventurers.erase(target)
							if dead_position < current_turn:
								current_turn -= 1
							deaths.append(target_copy)
					else:
						damages.append(0)	# --- Replay Storage
					attacks_used += 1
			encounter_event("attack",attacker,targets,rolls,damages,attack_name)	
			for dead in deaths: 	# --- Replay Storage
				encounter_event("death",dead)
## --------------------------------- ADVENTURER ATTACK ----------------------------------- ##
	if current_combatant is NPC:
		var crawler : NPC = current_combatant
		var weapon : Weapon = crawler.equipped_weapon
		if amount_alive("monster") <= 0:
			print("MONSTERS DEAD")
			end_encounter("win")
			return
		else:
			attacker = current_combatant.duplicate(true)	# --- Replay Storage
			
			for attackno in crawler.stats["number_of_attacks"]:
				target = monsters[randi_range(0,monsters.size()-1)]
				target_copy = target.duplicate(true)# --- Replay Storage
				targets.append(target_copy)	# --- Replay Storage
				print(crawler.character_name, " is attacking ", target.monster_name, " for ",crawler.stats["number_of_attacks"]," attacks")

				var damage : int = 0
				var roll : int = crawler.stats[weapon.stat_used()] + randi_range(1,20)
				rolls.append(roll)		# --- Replay Storage
				print("Attack Roll: ", roll)
				for attacks in weapon.number_of_dice:
					damage += randi_range(1,weapon.damage_die) + crawler.stats[weapon.stat_used()]
				if roll >= target.evasion:
					if target.resistances.has(weapon.attack_type()):
						damage = int(damage/2)
					damage -= target.armor
					if damage <= 0:
						damage = 0
					if randi_range(1,6) == 1 and damage > 0:
						weapon.durability -= 1
					target.HP -= damage
					print("Damage: ", damage)
					print(target.monster_name, " HP: ", target.HP)
					print("---")
					damages.append(damage)	# --- Replay Storage
					if target.HP <= 0 and initiative.has(target):
						var dead_position : int = turn_order.find(initiative[target])
						turn_order.remove_at(dead_position)
						initiative.erase(target)
						monsters.erase(target)
						kill_monster.emit(target.monster_ID,-1)
						if dead_position < current_turn:
							current_turn -= 1
						deaths.append(target_copy)
				else:
					damages.append(0)	# --- Replay Storage
			encounter_event("attack",attacker,targets,rolls,damages,attack_name)	
			for dead in deaths: 	# --- Replay Storage
				encounter_event("death",dead)
	if current_turn < turn_order.size()-1:
		current_turn += 1
	else:
		current_turn = 0
		taken_turn.clear()
	
	next_turn()
func end_encounter(winorlose:String)->void:
	if winorlose == "win":
		print("----- ENCOUNTER VICTORY -------")
		print_encounter_log()
		encounter_done.emit(true)
	else:
		print("----- ENCOUNTER DEFEAT -------")
		print_encounter_log()
		encounter_done.emit(false)

func roll_initiative()->void:
	var roll:int = 0
	var temp_initiative : Dictionary = {}
	for crawler in adventurers:
		roll = crawler.get_stat("dexterity") + randi_range(1,20)
		initiative[crawler] = roll
		turn_order.append(roll)
	for baddie in monsters:
		roll = baddie.initiative_bonus + randi_range(1,20)
		initiative[baddie] = roll
		print("MONSTER ADDED: ", baddie.get_NPC_name())
		turn_order.append(roll)
	turn_order.sort()
	turn_order.reverse()
	
	##DEBUGGING TOOL
	var initiative_print:Array[String] = []
	for char in initiative.keys():
		initiative_print.append(str(char.get_NPC_name(), " : ", initiative[char]))
		#print(char)
	print("Initiative dictionary: ", initiative_print)
	print("Turn order: ", turn_order)
	print("------------------------------")

	
func amount_alive(adventurerormonster:String)->int:
	var amountalive : int = 0
	if adventurerormonster == "adventurer":
		for crawler in adventurers:
			if crawler.stats["HP"] > 0:
				amountalive += 1
	elif adventurerormonster == "monster":
		for baddie in monsters:
			if baddie.HP > 0:
				amountalive += 1
	return amountalive

func encounter_event(type:String,entity1:Resource,entity2:Array[Resource] = [],roll:Array[int] = [],damage: Array[int] = [],attack_name:String = "")->void:
	match type:
		"attack":
			encounter_log.append({
				"type" : type,
				"attacker" : entity1,
				"target" : entity2,
				"roll" : roll,
				"damage" : damage,
				"attack_name" : attack_name
			})
		"death":
			encounter_log.append({
				"type" : type,
				"entity" : entity1
			})
func print_encounter_log()->void:
	for event in encounter_log:
		print("EVENT: ", event["type"])
		if event["type"] == "attack":
			print("Attacker: ", event["attacker"].get_NPC_name())
			print("Attack: ", event["attack_name"])
			for index in event["target"].size():
				print("Target: ", event["target"][index].get_NPC_name())
				print("Attack Roll: ", event["roll"][index])
				print("Damage: ", event["damage"][index])
		elif event["type"] == "death":
			print("Death: ", event["entity"].get_NPC_name())
		print("-------------------")
