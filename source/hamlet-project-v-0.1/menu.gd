extends Control

func _ready():
	GLOBAL.main = self

func _on_button_pressed() -> void:
	$Control.visible = false
	GLOBAL.start_game()
