extends Resource
class_name Trap

@export var trap_name : String
@export var trap_uses : int = 1
@export var skill_check : skillsUsed
enum skillsUsed {strength,dexterity,wisdom,intelligence}
@export var failstate : failStates
enum failStates {damage, armordamage, weaponloss, pathloss}
@export var failstate_amount:int
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
