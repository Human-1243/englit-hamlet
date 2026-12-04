extends ColorRect

func _ready():
	$Label.text = self.get_meta('message')
	var tw = create_tween()
	tw.tween_property(self, "modulate", Color(255, 255, 255, 255), 0.5)
	await tw.finished
	tw.stop()
	await get_tree().create_timer(0.5).timeout
	tw = create_tween()
	tw.tween_property(self, "modulate", Color(255, 255, 255, 0), 0.5)
	await tw.finished
	self.queue_free()
	GLOBAL.end_game()
