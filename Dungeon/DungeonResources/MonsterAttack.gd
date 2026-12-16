extends Resource
class_name MonsterAttack
@export var damage_die:damageDice
enum damageDice {D6 = 6, D8 = 8, D10 = 10, D12 = 12, D20 = 20}
@export var number_of_dice:int
@export var number_of_attacks:int
@export var attack_type:attackTypes
enum attackTypes {slashing,blunt,piercing,acid}
