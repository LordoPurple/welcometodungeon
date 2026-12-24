extends Node2D
@onready var anim_player: AnimationPlayer = %anim_player
@onready var dam_anim: AnimationPlayer = %dam_anim
@onready var roll_anim: AnimationPlayer = %roll_anim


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
func damage(amount:int)->void:
	%damagetext.show()
	if amount > 0:
		%damage.text = str(amount)
		anim_player.play("hit")
	else:
		%damage.text = "Miss!"
	dam_anim.play("hit")
func roll(amount:int)->void:
	%rolltext.show()
	%roll.text = str(amount)
	roll_anim.play("roll")
func body_animation_finished(animation_name:StringName)->void:
	if animation_name == "hit" or animation_name == "attack_normal":
		anim_player.play("idle")
		
func flip(on:bool = false)->void:
	if on:
		scale.x = -1
		%damagetext.scale.x = -1
		%rolltext.scale.x = -1
	else:
		scale.x = 1
		%damagetext.scale.x = 1
		%rolltext.scale.x = 1
