extends Node

## Scenes
const INVENTORY_ICON = preload("uid://cexsjn3w1xht3")
const INVENTORY_STACK_ICON = preload("uid://dbidgi2ipklx4")

const FURNITURE = preload("uid://kbrs7go78wjn")

## Weapon Resources
const LONGSWORD_IRON = preload("uid://c1ww60hewwhuw")

## Armor Resources
const GAMBESON = preload("uid://dsv1jwmovk282")

## Furniture Resources
const COUNTERTOP_DEFAULT = preload("uid://dqqxfw153qdpl")
const TEST_FURNITURE = preload("uid://cgya5supd6kbo")
##---------------- SHELVES
const SHELF_LONG = preload("uid://csa7pjheyn6k")
const SHELF_L = preload("uid://bd16y8uael5fd")
const SHELF_DOUBLE_MEDIUM = preload("uid://cabf5ruchcswn")
const TABLE_LARGE = preload("uid://de3eymhp4oppg")

func convert_to_copper(moneyvalue:Vector3)->int:
	var final_copper_value:int
	final_copper_value = (moneyvalue.x * 100) + (moneyvalue.y * 10) + (moneyvalue.z)
	return final_copper_value
func convert_to_gold(total_copper:int)->Vector3:
	var gold : int
	var silver : int
	var copper : int
	gold = total_copper / 100
	silver = (total_copper % 100) / 10
	copper = total_copper % 10
	return Vector3(gold,silver,copper)
func convert_to_string(total_copper:int) -> String:
	var gold : int
	var silver : int
	var copper : int
	gold = total_copper / 100
	silver = (total_copper % 100) / 10
	copper = total_copper % 10
	var moneystring : String = ""
	if gold > 0:
		moneystring += str(gold) + "g"
	if silver > 0:
		if gold > 0:
			moneystring += ","
		moneystring += str(silver) + "s"
	if copper > 0:
		if gold > 0 or silver > 0:
			moneystring += ","
		moneystring += str(copper) + "c"
	if gold == 0 and silver == 0 and copper == 0:
		moneystring = "0c"
	return moneystring
func get_item(itemname:String)->Resource:
	return get(itemname)
	#match itemname:
		#"COUNTERTOP_DEFAULT":
			#return COUNTERTOP_DEFAULT
		#"TEST_FURNITURE":
			#return TEST_FURNITURE
		#"SHELF_LONG":
			#return SHELF_LONG
		#"SHELF_L":
			#return SHELF_L
		#"TABLE_LARGE":
			#return TABLE_LARGE
		#"SHELF_DOUBLE_MEDIUM":
			#return SHELF_DOUBLE_MEDIUM
	return null
