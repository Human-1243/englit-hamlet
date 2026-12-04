extends Control

var hovered = false
var dragging = false
var locked = false
var in_slot = false
var discarding = false

var stats = {"color": "r", "rank": 4}
const suits = {"r": "Wrath", "g": "Apathy", "b": "Grief", "a": "Clarity"}
#draggable object. Represents the consciousness of Hamlet

func discard(): #animated discard. Basically just move it down
	discarding = true #this allows it to not mess up calculations
	var tw = create_tween()
	tw.tween_property(self, "global_position", Vector2(global_position.x, global_position.y + 500), 0.2)
	await tw.finished
	self.queue_free()
func _ready():
	size = Vector2(30, 50)
	stats = self.get_meta('stats')
	var color = stats.color
	var rank = stats.rank
	#load image
	$Draggable/Sprite2D.texture = load("res://Assets/card_back.png") #animation time!
	var tw = create_tween()
	tw.set_trans(Tween.TRANS_CIRC) #speed of tw. should be the derivative of a circle. 
	tw.tween_property($Draggable/Sprite2D, "scale", Vector2(0.01, 1.5), 0.5)
	await tw.finished
	tw.stop()
	tw = create_tween()
	tw.set_trans(Tween.TRANS_CIRC)
	var img = load("res://Assets/" + str(GLOBAL.card_data[color]) + "_" + str(rank) + "_" + (GLOBAL.name_data[color][rank -2]) + ".png")
	$Draggable/Sprite2D.texture = img
	tw.tween_property($Draggable/Sprite2D, "scale", Vector2(1.5, 1.5), 0.5)
	self.tooltip_text = '"' + GLOBAL.quote_data[GLOBAL.name_data[color][rank-2]] + '"\n' + (GLOBAL.name_data[color][rank -2]).to_pascal_case() + "\nSuit: " + suits[color] + "\nRank " + str(rank) 
	await get_tree().process_frame


func _process(_delta):
	#print(GLOBAL.dragging)
	self.scale = Vector2.ONE * (1 + 0.05 * int(hovered))
	self.z_index = int(hovered)
	if dragging:
		self.global_position = get_global_mouse_position()
	elif in_slot and not locked:
		reparent(GLOBAL.board.played)
		await get_tree().process_frame
		self.global_position = in_slot.global_position + Vector2(len(in_slot.objects) * 16 + 5, -7)
		in_slot.objects.append(self)
		locked = true
		GLOBAL.summate()
	
	#if (not dragging) and (not in_slot):
#		return_to_hand()
		

func return_to_hand():
	locked = false
	in_slot = false
	reparent(GLOBAL.holder)
	GLOBAL.holder.move_child(self, min(0, GLOBAL.holder.get_child_count() - 1))
	GLOBAL.summate()

func union(a, b):
	var temp = a.duplicate(true)
	temp.append(b)
	return temp

func _on_draggable_body_entered(body: Node2D) -> void:
	if body.is_in_group('slot'):
		if body.check_if_allowed(union(body.extract_data(),stats), body.rules):
			#this is a legal move ->proceed with it
			body.self_modulate.a = 255
			in_slot = body


func _on_mouse_entered() -> void:
	hovered = true


func _on_mouse_exited() -> void:
	hovered = false


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not locked:
		if Input.is_action_just_pressed('lmb'):
			dragging = true
		elif Input.is_action_just_released("lmb"):
			dragging = false
			if not in_slot:
				return_to_hand()
