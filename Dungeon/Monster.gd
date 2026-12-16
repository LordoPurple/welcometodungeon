extends Resource
class_name Monster

@export var level: int = 1
@export var monster_name:String
@export var monster_ID:String
@export var health : int
@export var evasion : int
@export var attacks:Array[MonsterAttack]
