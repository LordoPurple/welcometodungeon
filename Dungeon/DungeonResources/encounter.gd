extends RefCounted
class_name Encounter

var adventurers : Array[NPC]
var monsters : Array[Monster]
var initiative : Dictionary = {} # who got what roll
var turn_order : Array # stores the initivative roll
var taken_turn : Array[Resource] # whos had a turn already
var current_turn: int = 0
var current_combatat : Resource
func start_battle(crawlers:Array[NPC], baddies:Array[Monster])->void:
	adventurers = crawlers
	monsters = baddies
	roll_initiative()
	next_turn()
	return
	
func next_turn()->void:
	for turn_holder in initiative.keys():
		if !taken_turn.has(turn_holder) and initiative[turn_holder] == turn_order[current_turn]:
				current_combatat = turn_holder

			

func take_turn()->void:
	var target : Resource
	if current_combatat is Monster:
		var attack : MonsterAttack = current_combatat.attacks[randi_range(0,current_combatat.attacks.size()-1)]
		target = adventurers[randi_range(0,adventurers.size()-1)]	
		for number in attack.number_of_attacks:
			var roll : int = current_combatat.attack_bonus + randi_range(1,20)
			var damage : int = randi_range(1,attack.damage_die)
			var targeted_body_part:String
			var targeted_body_armor: Armor
			match randi_range(1,5):
					1:
						targeted_body_part = "head"
						targeted_body_armor = target.equipped_armor["head"]
					2:
						targeted_body_armor = target.equipped_armor["chest"]
					3:
						targeted_body_armor = target.equipped_armor["arms"]
					4:
						targeted_body_part = "legs"
					5:
						targeted_body_part = "feet"
			if roll >= target.stats["evasion"]:
				damage -= target.equipped_armor[targeted_body_part].durability
				if damage <= 0:
					damage = 0
				if 
				if randi_range(1,4) == 1:
					target.equipped_armor[targeted_body_part].durability -= 1
				target.stats["HP"] -= damage
			
	if current_turn < turn_order.size()-1:
		current_turn += 1
	else:
		current_turn = 0
func end_encounter()->void:
	pass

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
	
