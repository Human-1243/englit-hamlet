extends Control


func _ready():
	$Panel/Label.text = self.get_meta('code')[0]
	$Button.text = self.get_meta('code')[1]
	$Button2.text = self.get_meta('code')[2]

func _on_button_pressed() -> void:
	GLOBAL.do_action(self.get_meta('code')[1])
	self.queue_free()

func _on_button_2_pressed() -> void:
	GLOBAL.do_action(self.get_meta('code')[2])
	self.queue_free()
