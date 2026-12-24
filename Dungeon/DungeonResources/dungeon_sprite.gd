extends Node2D
@onready var anim_player: AnimationPlayer = %anim_player
@onready var dam_anim: AnimationPlayer = %dam_anim
@onready var roll_anim: AnimationPlayer = %roll_anim
const BLOCKED_CHEST = preload("uid://f3nu1jdagbtp")
const BLOCKED_FEET = preload("uid://ctnu1jmrhxxfp")
const BLOCKED_HELM = preload("uid://5c15f5dussoj")
const BLOCKED_LEGS = preload("uid://cvwoxlkwbeh53")


func _ready() -> void:
	anim_player.animation_finished.connect(body_animation_finished)

func load_spritesheet(spritesheet:Texture2D)->void:
	%npcsprite.texture = spritesheet
func play_anim(anim:String)->void:
	match anim:
		"idle":
			anim_player.play("idle")
		"run":
			anim_player.play("run")
		"attack":
			anim_player.play("attack_normal")
		"dead":
			anim_player.play("dead")
func damage(amount:int,armor_blocked:int = 0,armor_hit : Armor = null, armor_damaged:bool = false)->void:
	%damagetext.show()
	if amount > 0:
		%damagelabel.show()
		%damage.text = str(amount)
		anim_player.play("hit")
	elif armor_blocked > 0:
		%damage.hide()
		%damagelabel.text = "Blocked"
		#%damagelabel.hide()
	else:
		%damage.hide()
		%damagelabel.text = "Miss!"
		#%damagelabel.hide()
	print("Armor blocked: ", armor_blocked)
	print("Armor hit: ", armor_hit)
	if armor_blocked > 0:
		
		%armorblocked.show()
		%armorblock.text = str(armor_blocked)
		match armor_hit.slot_worn():
			"head":
				%armorblocked.texture = BLOCKED_HELM
			"chest":
				%armorblocked.texture = BLOCKED_CHEST
			"legs":
				%armorblocked.texture = BLOCKED_LEGS
			"feet":
				%armorblocked.texture = BLOCKED_FEET
	else:
		%armorblocked.hide()
	dam_anim.play("hit")
func roll(amount:int)->void:
	%rolltext.show()
	%roll.text = str(amount)
	roll_anim.play("roll")
func body_animation_finished(animation_name:StringName)->void:
	if animation_name == "hit" or animation_name == "attack_normal":
		anim_player.play("idle")
		
func flip(on:bool = false)->void:
	%npcsprite.flip_h = on
