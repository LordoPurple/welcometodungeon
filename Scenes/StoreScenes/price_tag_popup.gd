extends Control
var item:Item

func show_item(item_selecting:Item)->void:
	item = item_selecting
	%EstValue.text = "Est. Val. "
	%HighestSold.text = "Highest Sold "
	%tags.text = ""
	var itemsize:String = ""
	if item.get_body_size() != "medium" and item.get_body_size() != "any":
		itemsize = " (" + item.get_body_size() + ")"
	%ItemName.text = item.get_item_name() + itemsize
	%Category.text = str(item.get_item_type()).capitalize()
	%UsableClasses.text = ", ".join(item.classes_that_use()).capitalize()
	if item.get_item_type() == "weapon":
		%Category.text += str(" (" + item.get_weapon_type().capitalize() + ")")
		if item.weapon_handling() == "two_handed":
			%Category.text += "(2H)"
		else:
			%Category.text += "(1H)"
	elif item.get_item_type() == "armor":
		%Category.text += str(" (" + item.slot_worn().capitalize() + ")")

	var item_est_value: Dictionary = item.estimate_value()
	%EstValue.text += str(ItemRegistry.convert_to_string(item_est_value["min"])) + " - " + str(ItemRegistry.convert_to_string(item_est_value["max"]))
	%HighestSold.text += str(ItemRegistry.convert_to_string(PlayerManager.highest_sold_value(item)))

	for tag in item.get_item_tags():
		%tags.text += tag + "  "
	show()
	reset_size()
