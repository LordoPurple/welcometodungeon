extends Node

const STOREFRONT = "uid://v316p22qiy3v"
const DUNGEON = "uid://d27uhjwjdan8w"
const DUNGEON_REPLAY = "uid://djgkiva57fxqk"

##UI
const FURNITURE_DRAG_PREVIEW = "res://Scenes/furniture_drag_preview.tscn"
const ITEM_DRAG_PREVIEW = preload("uid://cj5om1v7soff7")
const ITEM_NODE_2D = preload("uid://cm1jtp2ywihqm")
const PURCHASE_ITEM_AND_PRICE = preload("uid://dl7np4psbfvh5")

#Dungeon Menu
const DUNGEON_RESULTS_LISTING = preload("uid://ml4l0610a0o8")
const DUNGEON_RESULTS = preload("uid://d27uhjwjdan8w")

#Dungeon Replay
const DUNGEON_SPRITE = preload("uid://bg1o0uifcbodh")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func Scene(path:String) -> String:
	match path:
		"STOREFRONT":
			return STOREFRONT
		"DUNGEON":
			return DUNGEON
		"DUNGEON_REPLAY":
			return DUNGEON_REPLAY
		"FURNITURE_DRAG_PREVIEW":
			return FURNITURE_DRAG_PREVIEW
	return "no path found"
