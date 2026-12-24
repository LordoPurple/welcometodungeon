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
	adventurers.clear()
	for crawler in crawlers:
		if crawler.stats["HP"] > 0:
			adventurers.append(crawler)
	monsters = baddies.duplicate(true)
	encounter_log.append({
		"type" : "start",
		"monsters" : monsters.duplicate()
	})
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
	var armor_hit: Array[Armor] = []
	var armor_blocked: Array[int] = []
	var armor_damaged: Array[bool] = [false]
	var attack_name:String
	## ---------------------------- ##
	if current_combatant is Monster:
		if amount_alive("adventurer") <= 0:
			print("ADVENTURERS DEAD")
			end_encounter("lose")
			return
		else:
			attacker = current_combatant
			var attack : MonsterAttack = current_combatant.attacks[randi_range(0,current_combatant.attacks.size()-1)]
			attack_name = attack.attack_name
			var already_targeted : Array[NPC]

			# select targets
			for targetno in attack.number_of_targets:
				if already_targeted.size() >= adventurers.size():
					break

				target = adventurers[randi_range(0,adventurers.size()-1)]

				while already_targeted.has(target):
					target = adventurers[randi_range(0,adventurers.size()-1)]

				print(current_combatant.monster_name," attacking ", target.character_name)
				already_targeted.append(target)
				targets.append(target)

			# Make attacks
			for number in attack.number_of_attacks:
				var roll : int = current_combatant.attack_bonus + randi_range(1,20)
				rolls.append(roll)
				print("Attack roll: ", roll)

				for selected_target in already_targeted:
					var damage : int = 0
					
					for attacks in attack.number_of_dice:
						damage += randi_range(1,attack.damage_die)

					var targeted_body_armor : Armor
					match randi_range(1,4):
						1:
							targeted_body_armor = selected_target.equipped_armor["head"]
							armor_hit.append(targeted_body_armor)
						2:
							targeted_body_armor = selected_target.equipped_armor["chest"]
							armor_hit.append(targeted_body_armor)
						3:
							targeted_body_armor = selected_target.equipped_armor["legs"]
							armor_hit.append(targeted_body_armor)
						4:
							targeted_body_armor = selected_target.equipped_armor["feet"]
							armor_hit.append(targeted_body_armor)
					
					if roll >= selected_target.stats["evasion"]:
						if targeted_body_armor.resistances.has(attack.attack_type):
							damage = int(damage/2)
							
						armor_blocked.append(min(damage, targeted_body_armor.durability))
						damage -= targeted_body_armor.durability
						if damage <= 0:
							damage = 0

						if randi_range(1,4) == 1 and damage > 0:
							armor_damaged.append(true)
							targeted_body_armor.durability -= 1
						else:
							armor_damaged.append(false)

						print("Damage to ",targeted_body_armor.slot_worn(), " ",targeted_body_armor.item_name," : ",damage)
						selected_target.stats["HP"] -= damage
						print("Target HP: ",selected_target.stats["HP"])
						print("---")

						damages.append(damage)

						if selected_target.stats["HP"] <= 0 and initiative.has(selected_target):
							var dead_position : int = turn_order.find(initiative[selected_target])
							turn_order.remove_at(dead_position)
							initiative.erase(selected_target)
							adventurers.erase(selected_target)

							if dead_position < current_turn:
								current_turn -= 1

							deaths.append(selected_target)
					else:
						damages.append(0)
						armor_blocked.append(0)
						armor_hit.append(null)
						armor_damaged.append(false)

			encounter_event("attack",attacker,targets,rolls,damages,attack_name,armor_hit,armor_blocked,armor_damaged)

			for dead in deaths:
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
			attacker = current_combatant	# --- Replay Storage
			
			for attackno in crawler.stats["number_of_attacks"]:
				target = monsters[randi_range(0,monsters.size()-1)]
				target_copy = target.duplicate(true)# --- Replay Storage
				targets.append(target)	# --- Replay Storage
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
						deaths.append(target)   # --- Replay Storage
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

func encounter_event(type:String,entity1:Resource,entity2:Array[Resource] = [],roll:Array[int] = [],damage: Array[int] = [],attack_name:String = "",armor_hit:Array[Armor] = [], armor_blocked:Array[int] = [], armor_damaged : Array[bool] = [])->void:
	match type:
		"attack":
			encounter_log.append({
				"type" : type,
				"attacker" : entity1,
				"target" : entity2,
				"roll" : roll,
				"damage" : damage,
				"attack_name" : attack_name,
				"armor_hit" : armor_hit,
				"armor_blocked" : armor_blocked,
				"armor_damaged" : armor_damaged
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

			var target_count : int = event["target"].size()

			for roll_index in event["roll"].size():
				print("Attack Roll: ", event["roll"][roll_index])

				for target_index in target_count:
					var damage_index : int = roll_index * target_count + target_index
					print("Target: ", event["target"][target_index].get_NPC_name())
					print("Damage: ", event["damage"][damage_index])
		elif event["type"] == "death":
			print("Death: ", event["entity"].get_NPC_name())
		print("-------------------")
