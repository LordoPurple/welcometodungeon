extends Node
@onready var dungeon_size : int = 1
@onready var depths_unlocked : int = 1
@onready var difficulty : int = 1
@onready var growth_rate : float = 0.1

#Level1Refs
const GOO_BOY = preload("uid://c5rwoojwt8pvl")
const REGULAR_RAT = preload("uid://cqaggiadx7u26")

@onready var monsters_by_level:Dictionary[int,Array] = {
	1 : [GOO_BOY,REGULAR_RAT]
}
