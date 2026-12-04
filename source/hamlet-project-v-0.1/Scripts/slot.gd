extends StaticBody2D

var objects = []
var rules

func _ready():
	self.self_modulate.a = 200
	#rules = self.get_meta('code')
	#check_if_allowed seems to work!
	#print(check_if_allowed([{"color": "r", "rank": 3},{"color": "b", "rank": 4}], {"color": "rgba", "rank": [2, 4], "tags": []}))

func update(): #call this in other nodes to init the ruleset. 
	self.position.y += 100 * self.get_meta('index') - 90
	self.position.x += 88
	rules = self.get_meta('code')
	var temp = ""
	$Sprite2D.texture = load("res://Assets/UI_" + rules.color+".png")
	
	temp += "Suits: " + GLOBAL.descriptors[rules.color] + "\n"
	$Sprite2D2/Label.text = str(int(rules.rank[0])) + '\n' + str(int(rules.rank[1]))
	temp += "Ranks " + str(int(rules.rank[0])) + '-' + str(int(rules.rank[1])) +"\n"
	if "isorank" in rules.tags:
		$UiIsorank.visible = true
		temp += "All cards must have the same rank\n"
	if "isocolor" in rules.tags:
		$UiIsocolor.visible = true
		temp += "All cards must have the same suit\n"
	if rules.sum != 0:
		$UiSum.visible = true
		$UiSum/Label.text = str(int(rules.sum))
		temp += "The sum of all cards must be no less than: " + str(int(rules.sum)) + "\n"
	if abs(rules.count[1]-rules.count[0]):
		$Label2.text = str(int(rules.count[0])) + "-" + str(int(rules.count[1])) + "\ncard(s)"
		temp += "Play " + str(int(rules.count[0])) + "-" + str(int(rules.count[1])) + " card(s)\n"
	else:
		$Label2.text = str(int(rules.count[1])) + '\ncard(s)'
		temp += "Play " + str(int(rules.count[1])) + " card(s)\n"
		$SlotBack.scale.x = 1 + 0.2 * int(rules.count[1] -1)
		$Sprite2D3.scale.x = 1 + 0.2 * int(rules.count[1] -1)
	if GLOBAL.tod == 0: #night. 
		#Edit the color of the card such that it can magically change its color based on Hamlet's mood. 
		$SlotBack.modulate = GLOBAL.calc_card_color()

	$SlotBack.tooltip_text = temp

func union(a, b):
	a.duplicate(true).append(b)
	return a

func extract_data():
	var temp = []
	for i in objects:
		temp.append(i.stats)
	return temp

func _process(_delta: float):
	if GLOBAL.selected_card:
		self.self_modulate.a = 200 + 55 * int(check_if_allowed(union(extract_data(), GLOBAL.selected_card.stats), rules))
	else:
		self.self_modulate.a = 150
	
func add_object(new):
	extract_data().append(new)

func sum(arr):
	var temp = 0
	for i in arr:
		temp += i.rank
	return temp

func check_if_complete(card_set, ruleset): #stronger version of check_if_allowed. 
	if not check_if_allowed(card_set, ruleset):
		return false
	
	if len(card_set) not in range(ruleset.count[0], ruleset.count[1] + 1):
		return false
	
	if sum(card_set) < ruleset.sum:
		return false
	
	return true
	

func check_if_allowed(card_set, ruleset):
	#check color
	var temp = null
	#ruleset = self.get_meta('code')
	#print(ruleset)
	#too many cards. (too few cards is stopped when attempting to perform action, not when slotting cards)
	if len(card_set) > ruleset["count"][1]:
		return false
	
	

	#each card: has a rank, and color. Check color
	for i in card_set:
		
		if !i.color in ruleset.color or !(!'isocolor' in ruleset.tags or (i.color == temp or temp == null)):
			return false
		if 'isocolor' in ruleset.tags:
			temp = i.color
	#rank
	for i in card_set:
		
		if !i.rank in range(ruleset.rank[0], ruleset.rank[1] +1) or !(!'isorank' in ruleset.tags  or (i.rank == temp or temp == null)):
			return false
		if 'isorank' in ruleset.tags :
			temp = i.rank
	return true


'''Slot Code Formatting:
	"color": any subset of the following set: rgba, where a is gray.  
	"rank": an array containing all allowed ranks
	"number": how many cards it can take. -1 means no limit. 
	"tags": isorank, isocolor, and/or exact (exactly (number) of cards)'''
