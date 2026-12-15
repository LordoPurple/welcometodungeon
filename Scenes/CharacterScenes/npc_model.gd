extends Sprite2D
var char_resource:NPC
@onready var head_anim: AnimationPlayer = $Head/AnimationPlayer
@onready var eyes_anim: AnimationPlayer = $Eyes/AnimationPlayer
@onready var leftarm_anim: AnimationPlayer = $LeftArm/AnimationPlayer
@onready var rightarm_anim: AnimationPlayer = $RightArm/AnimationPlayer
@onready var mood_indicator: AnimationPlayer = $RelationShipIndicator/AnimationPlayer
var face_expression:String = "smile"


@onready var helm: Sprite2D = %Helm
@onready var head: Sprite2D = %Head
@onready var eyes: Sprite2D = %Eyes
@onready var body: Sprite2D = %Body
@onready var left_arm: Sprite2D = %LeftArm
@onready var right_arm: Sprite2D = %RightArm
@onready var legs : Sprite2D = %Legs
@onready var feet : Sprite2D = %Feet
@onready var held : Sprite2D = %Held


func body_anim(bodypart:String,anim:String)->void:
	match bodypart:
		"head":
			if anim == "talking":
				if face_expression == "smile":
					head_anim.play("talk_smiling")
				elif face_expression == "frown":
					head_anim.play("talk_frowning")
			if anim == "default":
				if face_expression == "smile":
					head_anim.play("default_smile")
				elif face_expression == "frown":
					head_anim.play("default_frown")
		"eyes":
			eyes_anim.stop()
			eyes_anim.play(anim)
		"leftarm":
			leftarm_anim.stop()
			leftarm_anim.play(anim)
		"rightarm":
			rightarm_anim.stop()
			rightarm_anim.play(anim)
		"relationship":
			if anim == "up":
				mood_indicator.play("relationshipup")
			if anim == "down":
				mood_indicator.play("relationshipdown")
func change_relationship(charName: String, amount:int)->void:
	if amount == 0:
		return
	if amount > 0:
		body_anim("relationship","up")
	if amount < 0:
		body_anim("relationship","down")
	char_resource.change_relationship(charName,amount)
func expression(face:String,eyes_express:String = "default", leftarm_express:String = "default", rightarm_express = "default")->void:
	face_expression = face
	body_anim("eyes",eyes_express)
	body_anim("leftarm",leftarm_express)
	body_anim("rightarm",rightarm_express)
func set_NPC_to_model(charName:String)->void:
	char_resource = NPCManager.get_NPC(charName)
	#print("sent_NPC_to_model getting ", char_resource)
	if char_resource.get_texture("hat"):
		helm.texture = char_resource.get_texture("hat")
	helm.position = char_resource.get_position("hat")
	head.texture = char_resource.get_texture("head")
	head.position = char_resource.get_position("head")
	eyes.texture = char_resource.get_texture("eyes")
	eyes.position = char_resource.get_position("eyes")
	body.texture = char_resource.get_texture("body")
	body.position = char_resource.get_position("body")
	left_arm.texture = char_resource.get_texture("leftarm")
	left_arm.position = char_resource.get_position("leftarm")
	right_arm.texture = char_resource.get_texture("rightarm")
	right_arm.position = char_resource.get_position("rightarm")
	legs.texture = char_resource.get_texture("legs")
	if char_resource.get_texture("held"):
		held.texture = char_resource.get_texture("held")
		held.position = char_resource.get_position("held")
		held.rotation = char_resource.get_held_rotation()
		held.scale = char_resource.get_held_scale()
func clear_NPC_model() -> void:
	helm.texture = null
	helm.position = Vector2.ZERO

	head.texture = null
	head.position = Vector2.ZERO

	eyes.texture = null
	eyes.position = Vector2.ZERO

	body.texture = null
	body.position = Vector2.ZERO

	left_arm.texture = null
	left_arm.position = Vector2.ZERO

	right_arm.texture = null
	right_arm.position = Vector2.ZERO

	legs.texture = null

	held.texture = null
	held.position = Vector2.ZERO
	held.rotation = 0.0
	held.scale = Vector2.ONE
	
