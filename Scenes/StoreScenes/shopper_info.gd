extends Control
var npc : NPC
var charname : String
var race : String
var charclass : String
var budget : String
var likes : Array[String]
var dislikes : Array[String]
var requests : Array[String]



func assign_shopper(_npc : NPC, requestedItems:Array, requestedTags:Array)->void:
	#Remove old values
	likes.clear()
	dislikes.clear()
	requests.clear()

	npc = _npc
	charname = npc.character_name
	race = npc.species
	charclass = npc.character_class
	budget = ItemRegistry.convert_to_string(ItemRegistry.convert_to_copper(npc.money_on_hand))

	if npc.get_likes("revealed").size() <= 0:
		likes.append("Unknown")
		print("unknown added")
		print(likes)
	else:
		for like in npc.get_likes("revealed"):
			likes.append(like)

	if npc.get_dislikes("revealed").size() <= 0:
		dislikes.append("Unknown")
	else:
		for dislike in npc.get_dislikes("revealed"):
			dislikes.append(dislike)

	for request in requestedItems:
		if request["type"] == "weapon":
			var weapon_names: Array[String] = []
			for weapon_type in request["weapon_type"]:
				weapon_names.append(weapon_type.capitalize())
			var handling: String = ""
			if request["handling"] == "one_handed":
				handling = "1H "
			elif request["handling"] == "two_handed":
				handling = "2H "
			var weapon_list: String = ", ".join(weapon_names)
			if weapon_list.is_empty():
				weapon_list = "Any"

			requests.append(handling + "Weapon(" + weapon_list + ")")

		elif request["type"] == "armor":
			var armor_subtype: String = request["subtype"]
			if armor_subtype.is_empty():
				requests.append("Armor(Any)")
			else:
				requests.append("Armor(" + armor_subtype.trim_suffix("_armor").capitalize() + ")")

	for tag in requestedTags:
		requests.append(tag)
	var requests_string: String = ", ".join(requests)
	assign_menus()
func assign_menus()->void:
	#Clear old values
	%InfoLikesH.text = ""
	%InfoLikesV.text = ""
	%InfoDislikesH.text = ""
	%InfoDislikesV.text = ""
	
	
	%InfoCharNameH.text = charname
	%InfoCharNameV.text = charname
	%RaceH.text = race.capitalize()
	%RaceV.text = race.capitalize()
	%ClassH.text = charclass.capitalize()
	%ClassV.text = charclass.capitalize()
	%InfoBudgetH.text = budget
	%InfoBudgetV.text = budget
	for like in likes:
		%InfoLikesH.text += like
		%InfoLikesV.text += like
	for dislike in dislikes:
		%InfoDislikesH.text += dislike
		%InfoDislikesV.text += dislike
	for request in requests:
		var requests_string: String = ", ".join(requests)
		%InfoRequestsH.text = requests_string
		%InfoRequestsV.text = requests_string
func swap(vertorhor:String)->void:
	if vertorhor == "vertical":
		%CharFormHor.hide()
		%CharFormVert.show()
	if vertorhor == "horizontal":
		%CharFormHor.show()
		%CharFormVert.hide()
	return
