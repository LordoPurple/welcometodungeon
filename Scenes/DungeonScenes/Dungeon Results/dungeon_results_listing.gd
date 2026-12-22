extends Control

var crawl_log:Array[Dictionary]
var adventurers : Array[NPC]
var spritetexts : Array[TextureRect]
var crawl_success : String
func _ready() -> void:
	print("listing created")
	spritetexts.append(%Sprite1)
	spritetexts.append(%Sprite2)
	spritetexts.append(%Sprite3)
	spritetexts.append(%Sprite4)
func attach_data(log:Array[Dictionary],crawlers:Array[NPC])->void:
	print("listing attached")
	crawl_log = log
	adventurers = crawlers
	var crawler_count:int = 0
	for npc in crawlers:
		spritetexts[crawler_count].texture = npc.sprite_icon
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
