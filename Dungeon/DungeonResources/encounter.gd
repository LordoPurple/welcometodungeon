extends RefCounted
class_name Encounter

var adventurers : Array[NPC]
var monsters : Array[Monster]
var initiative : Dictionary = {} # who got what roll
var turn_order : Array # stores the initivative roll
var taken_turn : Array[Resource] # whos had a turn already
var current_turn: int = 0
var current_combatant : Resource
func start_battle(crawlers:Array[NPC], baddies:Array[Monster])->void:
	adventurers = crawlers
	monsters = baddies
	roll_initiative()
	next_turn()
	return
	
func next_turn()->void:
	for turn_holder in initiative.keys():
		if !taken_turn.has(turn_holder) and initiative[turn_holder] == turn_order[current_turn]:
				current_combatant = turn_holder

			

func take_turn()->void:
	var target : Resource
	if current_combatant is Monster:
		if !any_alive("adventurer"):
			end_encounter("lose")
			return
		else:
			var attack : MonsterAttack = current_combatant.attacks[randi_range(0,current_combatant.attacks.size()-1)]
			for targetno in attack.number_of_targets:
				target = adventurers[randi_range(0,adventurers.size()-1)]	
				for number in attack.number_of_attacks:
					var damage : int = 0
					var roll : int = current_combatant.attack_bonus + randi_range(1,20)
					for attacks in attack.number_of_dice:
						damage += randi_range(1,attack.damage_die)
					var targeted_body_armor: Armor
					match randi_range(1,5):
							1:
								targeted_body_armor = target.equipped_armor["head"]
							2:
								targeted_body_armor = target.equipped_armor["chest"]
							3:
								targeted_body_armor = target.equipped_armor["arms"]
							4:
								targeted_body_armor = target.equipped_armor["legs"]
							5:
								targeted_body_armor = target.equipped_armor["feet"]
					if roll >= target.stats["evasion"]:
						if targeted_body_armor.resistances.has(attack.attack_type):
							damage = int(damage/2)
						damage -= targeted_body_armor.durability
						if damage <= 0:
							damage = 0
						if randi_range(1,4) == 1 and damage > 0:
							targeted_body_armor.durability -= 1
						target.stats["HP"] -= damage
						if target.stats["HP"] <= 0:
							var dead_position : int = turn_order.find(initiative[target])
							turn_order.remove_at(dead_position)
							initiative.erase(target)
							if dead_position < current_turn:
								current_turn -= 1
	if current_combatant is NPC:
		if !any_alive("monster"):
			end_encounter("lose")
			return
		else:
			target = monsters[randi_range(0,monsters.size()-1)]	
	if current_turn < turn_order.size()-1:
		current_turn += 1
	else:
		current_turn = 0
func end_encounter(winorlose:String)->void:
	if winorlose == "win":
		print("Good fight! Encounter won")
	else:
		print("BAD fight! Encounter LOST!")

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
		turn_order.append(roll)
	turn_order.reverse()
	
func any_alive(adventurerormonster:String)->bool:
	var somealive : bool = false
	if adventurerormonster == "adventurer":
		for crawler in adventurers:
			if crawler.stats["HP"] > 0:
				somealive = true
	elif adventurerormonster == "monster":
		for baddie in monsters:
			if baddie.HP > 0:
				somealive = true
	return somealive
