extends Sprite2D

const SELECTOR_1X1 = preload("uid://du0wkfrmyacnq")
const SELECTOR_2X1 = preload("uid://c3b8g7jeltlgn")
const SELECTOR_2X2 = preload("uid://ctp6m6asjipp5")


var pixel_offset : int


func set_size(size:Vector2i)->void:
	match size:
		Vector2i(1,1):
			print("small selector")
			texture = SELECTOR_1X1
			pixel_offset = 0
		Vector2i(2,1):
			print("medium selector")
			texture = SELECTOR_2X1
			pixel_offset = 16
		Vector2i(2,2):
			print("medium selector")
			texture = SELECTOR_2X2
			pixel_offset = -32
			
	return
