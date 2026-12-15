extends Node


##------------------------- SFX
#Menus
const BOOK_CLOSE = preload("uid://dftx8qavhwiah")
const BOOK_OPEN = preload("uid://dn4nvoytvewgg")
const ITEM_PICKUP = preload("uid://cuj4o8x086jip")
const PAPER_MENU_CLOSE = preload("uid://cpljm6f1tubnq")
const PAPER_MENU_OPEN = preload("uid://dj2evjxgqu3jd")
#Typing
const TYPING_SOUND_1 = preload("uid://bju67iqxrw4x2")
const TYPING_SOUND_2 = preload("uid://drcq2qgxvswg0")
const TYPING_SOUND_3 = preload("uid://dq7du51sdbsdl")
const TEST_TYPE = preload("uid://cdq1sl84oj4ly")

#Item Drops
const CLOTH_DROP = preload("uid://cp5hsv1er6fyk")
const COINSPICKUP = preload("uid://bfam45kba50q0")
const HARDOBJECTDROP = preload("uid://c0y7s8li4rwgf")

##------------------------- Music
const PLACEHOLDER_PLAYERSHOP = preload("uid://dnfowk1cyi0x1")
const PLACEHOLDER_PLAYERSHOP_2 = preload("uid://etuc42iuwxrh")


var bgm_player : AudioStreamPlayer
var sfx_player : AudioStreamPlayer
var typing_player : AudioStreamPlayer
func _ready() -> void:
	sfx_player = AudioStreamPlayer.new()
	bgm_player = AudioStreamPlayer.new()
	typing_player = AudioStreamPlayer.new()
	add_child(sfx_player)
	add_child(bgm_player)
	add_child(typing_player)
func play_sfx(sound: AudioStream) -> void:
	sfx_player.stream = sound
	sfx_player.play()
func play_music(sound: AudioStream) -> void:
	bgm_player.stream = sound
	bgm_player.play()
func play_typing(on:bool)->void:
	typing_player.stream = TYPING_SOUND_3
	typing_player.stream.loop = true
	
	if on:
		typing_player.play(randi_range(0,4))
	else:
		typing_player.stop()
		
func play_text_blip(letter: String, letter_index: int, speed: float) -> void:
	typing_player.stream = TEST_TYPE
	if letter.strip_edges().is_empty():
		return

	typing_player.play()		
