extends Control

var crawl_log:Array[Dictionary]
var adventurers : Array[NPC]
var spritetextures : Array[TextureRect]
var crawl_success : String
func _ready() -> void:
	print("listing created")
	spritetextures.append(%Sprite1)
	spritetextures.append(%Sprite2)
	spritetextures.append(%Sprite3)
	spritetextures.append(%Sprite4)
func attach_data(log:Array[Dictionary],crawlers:Array[NPC])->void:
	print("listing attached")
	crawl_log = log
	adventurers = crawlers
	var crawler_count:int = 0
	for npc in crawlers:
		spritetextures[crawler_count].texture = npc.sprite_icon
		crawler_count += 1
	if crawlers.size() > 1:
		%SpriteSpacer.add_theme_constant_override("margin_left",(adventurers.size()-1) * -12)
		%PartyName.text = adventurers[0].party_name
	else:
		%PartyName.text = adventurers[0].get_NPC_name()
	%StampMargin.add_theme_constant_override("margin_top",78)
	%StampMargin.add_theme_constant_override("margin_left",randi_range(-3,36))
	if crawl_log[-1]["result"] == "failure":
		%Stamp.texture = preload("uid://0y23boaqw7iq")
func set_sprites()->void:
	return



func _on_panel_container_mouse_entered() -> void:
	%selector.show()
	print("listing hovered")


func _on_panel_container_mouse_exited() -> void:
	%selector.hide()



func _on_panel_container_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			GameManager.change_scene("DUNGEON_REPLAY")
			#await GameManager.current_scene.ready
			GameManager.current_scene.load_crawl_info(crawl_log,adventurers)
			GameManager.current_scene.follow_log()
