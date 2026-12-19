extends Resource
class_name MonsterAttack
@export var attack_name:String
@export var damage_die:damageDice
enum damageDice {d4 = 4, d6 = 6, d8 = 8, d10 = 10, d12 = 12, d20 = 20}
@export var number_of_dice:int
@export var number_of_attacks:int
@export var number_of_targets:int = 1
@export var attack_type:attackTypes
enum attackTypes {slashing,blunt,piercing,acid}
