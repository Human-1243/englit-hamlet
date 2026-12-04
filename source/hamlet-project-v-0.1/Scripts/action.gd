extends Control

var slot = preload("res://Scenes/slot.tscn")

var slots = []
'''
const dataset = {
	"contemplate": {"color": "g", "rank": [2, 3], "tags": [], "count": [1, 1], "time": "night", "sum": 0},
	"conviction of wrath": {"color": "r", "rank": [2, 6], "tags": [], "count": [-1, 12], "time": "all", "sum": 20},
	"conviction of grief": {"color": "b", "rank": [2, 6], "tags": ["isorank"], "count": [4, 4], "time": "all", "sum": 8},
	"channel": {"color": "br", "rank": [2, 4], "tags": ["isocolor"], "count": [2, 2], "time": "night", "sum": 0},
	"talk to horatio": {"color": "brg", "rank": [2, 5], "tags": [], "count": [1, 1], "time": "day", "sum": 0},
}
'''
#Above code is unneeded, and kept for archival purposes. 



func _ready():
	#await get_tree().process_frame
	
	var temp = self.get_meta('type')
	self.tooltip_text = Array(GLOBAL.tooltip_data[temp].split('\n'))[1] +'\n' #add the base tooltip
	$HBoxContainer/Label.text = temp.to_upper()
	for i in range(len(GLOBAL.action_data[temp])):
		#first item in the list is NOT a card slot. This current code is for a max of ONE actual slot. 
		if i == 0:
			continue
		var new_child = slot.instantiate()
		new_child.set_meta('code', GLOBAL.action_data[temp][i])
		new_child.set_meta('name', temp)
		
		new_child.set_meta('index', i + 0.55)
		new_child.update()
		await get_tree().process_frame
		self.add_child(new_child)
		slots.append(new_child)
	

func check():
	for i in slots:
		if !i.check_if_complete(i.extract_data(), i.rules):
			return false
	return true

func _process(_delta: float):
	$HBoxContainer/Button.disabled = !check()
		

func get_all_objects():
	var temp = []
	for i in slots:
		temp.append(i.objects)
	return temp
		


func _on_button_pressed() -> void:
	$HBoxContainer/Button.disabled = true #disable to avoid issues
	GLOBAL.proc_card_effects(self.get_meta('type'), get_all_objects(), self)
	for i in slots:
		for x in i.objects:
			x.discard()
		i.objects = []
	


func _on_button_2_pressed() -> void:
	for i in slots: #clear all
		for card in i.objects:
			card.return_to_hand()
		i.objects = []
