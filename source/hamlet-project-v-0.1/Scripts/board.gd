extends Control

@onready var played = $Played

func _ready():
	GLOBAL.board = self
	GLOBAL.holder = $Holder
	GLOBAL.action_holder = $ActionHolder
	GLOBAL.card_data_holder = $Panel/Label
	GLOBAL.logger = $Panel2/Label
	GLOBAL.time_track = $Sprite2D
	GLOBAL.pawn = $Sprite2D2
	GLOBAL.daynum = $Label


func _on_button_pressed() -> void:
	GLOBAL.reroll()


func _on_button_2_pressed() -> void:
	for i in range(2):
		GLOBAL.draw([['r', 2], ['r', 3], ['r', 4], ['r', 5], ['r', 6], ['g', 2], ['g', 3], ['g', 4], ['g', 5], ['g', 6], ['b', 2], ['b', 3], ['b', 4], ['b', 5], ['b', 6]])
	for i in GLOBAL.action_holder.get_children(): #return all played to hand
		i._on_button_2_pressed() #return to hand
	GLOBAL.new_turn(GLOBAL.scripting[[GLOBAL.day, GLOBAL.tod]] if [GLOBAL.day, GLOBAL.tod] in GLOBAL.scripting.keys() else [])
	
