extends Node

var card = preload('res://Scenes/card.tscn')
var game = preload("res://Scenes/board.tscn")
var action = preload("res://Scenes/action.tscn")

var history = []

const card_data = {
	"r": "wrath", "g": "inaction", "b": "grief", "a": "action"
}

const name_data ={"r": ["annoyance", "resentment", "hatred", "wrath", "vengeance"], "g": ["doubt", "detachment", "enstrangement", "powerlessness", "nihilism"], "b": ["sadness", "sorrow", "grief", "melancholy", "despair"], "a": ["motivation", "", "conviction"]}
const quote_data = {
	"annoyance": "“Seems,” madam? Nay, it is. I know not “seems.”", 
	"resentment": "These tedious old fools.", 
	"hatred": "Thou wretched, rash, intruding fool, farewell.", #H -> Po here. The hate twd Po is evident, and builds upon W3. 
	"wrath": "My thoughts be bloody or be nothing worth!", #Consumation of hamlet in wrath. 
	"vengeance": "Here, thou incestuous, murd’rous, damnèd Dane,", #H KILLs C. 
	"doubt": "’Tis an unweeded garden / That grows to seed", #roots of doubt
	"detachment": "Denmark’s a prison.", #hamlet is detached from the aspects of life. 
	"enstrangement": "Almost as bad, good mother, /As kill a king", #hamlet dislikes his mother.
	"powerlessness": "I do not know /Why yet I live to say “This thing’s to do”", #hamlet is indecisive, and has little power over his own lot in life.
	"nihilism": "To what base uses we may return, Horatio!", #hamlet figures there is no meaning to life.
	#Sadness ones are a mix of Hamlet and Ophelia quotes. 
	"sadness": "O, my prophetic soul! My uncle!", #hamlet knows that Claudius the murderer, and feels more grief for his dad.
	"sorrow": "I have of late, [...] lost all my mirth", #hamlet is sad basically. One may take this at face value. 
	"grief": "O, what a noble mind is here o’erthrown!", #Quote from ophelia, means that she laments Hamlet
	"melancholy": "[B]ut I cannot choose but weep", #Ophelia says this. Take at face value that she is grieving for her father
	"despair": "To what base uses we may return, Horatio!", #Same quote as Nihilism. Fundamentally, both have similar outcomes for Hamlet, and eventually, Hamlet will die like anyone else. In his final moments, he says that he's doomed, and accepts his fate. 
	"motivation": "I, [...] May sweep [swiftly] to my revenge.", #face value. 
	#DISCONTINUED: "certainty": "I’ll have grounds /More relative than this.",#Hamlet needs certainty of Claudius's guilt. 
	"conviction": "My thoughts be bloody or be nothing worth!"#Same as Wrath. Wrath fuels hamlet's convictions. 
}
#pick one quote from each act as the thing. DO NOT SPEND TOO MUCH TIME ON THIS PART!
#green cards: rank 2 is a motivation, rank 4 is a conviction. 

#The percent of getting "???" as a tooltip is equal to the sum of all cards in hand.
#Terminology: 
	#Convert: turn a card of some type to another type of equal rank. 
	#Draw: draw a card of some specified type. 
const tooltip_data = {
	"talk to polonius": "I talk to the king's counsellor in a long and unfruitful conversation. \nReturn all played cards to hand. ",
	"talk to horatio": "I talk to my truest friend and relieve some mental burden. \nDecrease Madness by 2",
	"talk to claudius": "I meet my enemy and steel myself to act. \nConvert any Grief cards played to Wrath cards",
	"talk to gertrude": "I see what my mother has become, and remember the simpler times. \nDraw a Grief card of rank 2-4",
	"channel": "Alone in my room, I gather my emotions together. \nDraw two copies of the first played card. Discard the second",
	"cry": "Drowning in despair, I spend the night crying, and cursing my powerlessness. \n",
	#NOT IMPLEMENTED: "record": "I observe the court, and an idea pops into my mind. \nDraw a Plan card (Green, 3), and Discard the played card. ",
	"dwell": "I pool together my strongest emotions, and receive renewed determination. \nDraw a Motivation card (Green, 2). ",
	"reminisce": "Powerless, I try to recall simpler times. \nDraw a Grief or Apathy card of rank 2-3",
	"contemplate": "Powerless, I try to recall simpler times. \nDraw a Grief or Apathy card of rank 2-3",
	"conviction of wrath": "I gather up my overwhelming anger. \nDraw a Conviction",
	"conviction of grief": "I gather up my engulfing grief. \nDraw a Conviction",
	"spirit communion": "I talk to the ghost of Old Hamlet, dispelling my doubt. \nPass your turn without consequence.",
	"talk to ophelia": "As I talk to my ex-girlfriend, I feel nostalgia for simpler times. \nIncrease the rank of played Grief cards by +1.",
	"soliloquize": "Alone in my room, I work up my feelings. \nDraw 2 cards of rank 2-4 of a random suit.",
	"revelation": "The ghost of Old Hamlet informs me of his murder. \nDiscard all played Apathy cards.",
	"desperation": "I struggle desperately to work up the emotions I need to finish my task. \nDraw 6 Wrath cards and 2 Apathy cards. This is very dangerous.",
	"frustration": "Seeing all the corruption around I has made I enraged. \nIncrease the rank of played Wrath cards by +1",
	"meditate": "I release my feelings by meditation. \nReduce rank of played cards to 2.",
	"purge": "I lock myself away in my room, trying desperately to clear my emotions. \nDiscard 2, then draw an Apathy card of rank 2-3.",
	"lament": "Memories come back to me about my simpler past, willing me to act. \nDiscard an Apathy card, then draw a Grief card of rank 2, 4, or 6.",
	"self hatred": "I chastise myself on my Apathy. \nDiscard 4 Apathy cards, then draw a Wrath card for each card discarded. Gain 2 Madness.",
	"scheme": "I channel my feelings into a coherent plan. \nDraw a Motivation (Green, 2)",
	"act": "I try my best to 'act' mad. In that time, I work up my emotions. \nDraw a card. Increase Madness by 1.",
}

#key: [day, time of day]. Value: ["all", "scripted", "actions"], max 3
const scripting = {
	[1, 0]: ["revelation", "revelation", "revelation"]
}
const textoptions = {
	[1, 2]: ["Today, I saw my old schoolfriends Rosencrantz and Guildenstern. They greet me warmly, and I reciprocate as I would to old friends. However, something about them seems a bit off. I can't quite put my finger on it, but I have a feeling they aren't coming to talk to me for old times' sake alone. There may be a darker force at play here, one of deception and treachery...", "Question them", "Ignore them"],
	[6, 2]: ["The play was a success. I now know that Claudius is guilty, and it just so happens I have him cornered. He is praying, unarmed and vulnerable, and I can finish him off here and now. Yet, it's immensely unjust that the killer of my father should go to heaven, yet my father himself, a far nobler soul, is stuck in purgatory. ", "Kill him", "Let him be"],
	[7, 1]: ["Today, Claudius called me to court. He wants to exile me to England, as he thinks it will let me get my grief out. However, I think he's just trying to get rid of me, or something to that effect. Defying him means I will have to enact drastic measures though, and I'm not sure of the consequences of that. ", "Accept it", "Reject it"],
}

const descriptors = {
	"bgr": "Wrath, Grief, and/or Apathy", 
	"r": "Wrath", 
	"b": "Grief", 
	"g": "Apathy", 
	"bg": "Grief and/or Apathy", 
	"br": "Grief and/or Wrath", 
	"gr": "Apathy and/or Wrath", 
	"a": "Action"
}

var daynum
var diff = 0
var dragging = false
var selected_card #dnamically updates
var player #set upon start
var board #also set upon start :(
var action_holder #set upon start
var card_data_holder #set upon start
var time_track
var pawn
var holder
var action_data
var main
var logger
var len_log = 0
var current_actions = []
var done_actions = []
var hamlet_stats = {"count": 15, "sum": 48, "reroll": 3}

var madness = 0 #madness provides a chance that your action fails. Also, add madness to the sum of your cards
var tod = -1
var day = 0

func get_from_json(path):
	var temp = FileAccess.get_file_as_string(path)
	return JSON.parse_string(temp)

func _ready():
	action_data = get_from_json("res://Misc/actions.json")
	await get_tree().process_frame
	


func draw(cardset, rig = null, bypass = false): #bypass allows ignoring draw effects. 
	var temp = count_type()
	var rng = RandomNumberGenerator.new()
	if bypass:
		temp = {"r": 0, "g": 0, "b": 0}
	if not rig:
		var new_child = card.instantiate()
		var data = cardset[randi_range(0, len(cardset)-1)] #uniforml generate a card
		if rng.randf() < temp["r"] / 50.0 and data[0] != "a": #2% for each rank of Wrath to uprank cards. 
			data[1] = min(data[1] + (1 + int(data[0] == "r")), 6) #max rank is VI
			update_log("My Wrath fuels my newfound emotion.\n")
		if rng.randf()< temp["g"] / 50.0 and data[0] == "g":
			draw([], {"color": data[0], "rank": data[1]}, true)
			update_log("My Apathy amplifies my dread.\n")
		new_child.set_meta('stats', {"color": data[0], "rank": data[1]})
		holder.add_child(new_child)
	else: 
		var new_child = card.instantiate()
		if rng.randf() < temp["r"] / 50.0 and rig.color != "a": #2% for each rank of Wrath to uprank cards. 
			rig.rank = min(rig.rank + (1 + int(rig.color == "r")), 6) #max rank is VI
			update_log("My Wrath fuels my newfound emotion.\n")
		if rng.randf()< temp["g"] / 50.0 and rig.color == "g":
			draw([], rig, true)
			update_log("My Apathy amplifies my dread.\n")
		new_child.set_meta('stats', rig)
		holder.add_child(new_child)
	summate()#recalculate here

func load_action(script = null): #generates a new action. Can be scripted to produce specific results. 
	#init time of day, which is used to determine validity of generated action
	
	var time_of_day = "night" if tod == 0 else "day"
	var temp
	var selected
	if not script:
		#generate an action name
		temp = (action_data.keys())
		temp.shuffle()
		#selected = temp[0] #default. HOPEFULLY this isn't needed
		for i in temp:
			#check act and duplicates. /2.0 needed to bypass error
			if day in range(action_data[i][0][0], action_data[i][0][1] + 1) and i not in current_actions:
				if action_data[i][0][2] == time_of_day:
					current_actions.append(i)
					selected = i #overwrite temp
					break
		
	else:
		selected = script
		current_actions.append(selected)
	#load up
	var new_child = action.instantiate()
	new_child.set_meta('type', selected)
	action_holder.add_child(new_child)
		
func check_win(): #check if the player has won. If yes, it will trigger some events. 
	var temp = 0
	var motivations = 0
	var convictions = 0
	#sum wrath cards
	for i in holder.get_children():
		if i.stats.color == 'r' and not i.discarding: #Wrath card. 
			temp += i.stats.rank #yo gng I just put i.stats.color am I cooked chat?
		elif i.stats.color == 'a':
			match i.stats.rank:
				2: #motivation
					motivations += 1
				4: #conviction
					convictions += 1
	return (temp > 15 and motivations >= 2 and convictions >= 2) #reduced from 20/3/2

func new_turn(scripted = [], bypass_time = false): #generate a set of 3 cards for the new turn. 
	#clear the old
	current_actions = []
	if action_holder.get_children():
		var tw = create_tween()
		tw.set_parallel()
		for i in action_holder.get_children():
			tw.tween_property(i, "modulate", Color(255, 255, 255, 0), 0.5)
		await tw.finished
		for i in action_holder.get_children():
			i.free()
		for i in board.played.get_children(): #played cards (apparently)
			i.free()
	
	#calculate time and day
	if not bypass_time:
		tod += 1
		if tod % 4 == 0: #new day. Triggers when ToD is 4. 
			day += 1
			tod = 0
		
		#update time and day
		var temp = (260 - 10 * day)/255.0
		time_track.modulate = Color(temp, temp, temp, 1.0)
		const x_coords = [320, 440, 585, 785]
		var tween = create_tween()
		tween.tween_property(pawn, "global_position", Vector2(x_coords[tod], pawn.global_position.y), 0.5)
		daynum.text = str("Dec. " + str(11 + day) + ", 1600")
	#add new cards
	for i in range(3):
		if scripted: #draw a scripted event
			if len(scripted) > i:
				load_action(scripted[i])
			else:
				load_action()
		else:
			load_action()
	summate()

func calc_card_color():
	var input = count_type()
	var temp = Vector3(input.r + input.g/2.0, input.b+input.g/2.0, input.g).normalized() * 1.442 #cube rt of 3
	return Color(temp.x, temp.y, temp.z)

func count_type():
	var temp = {"r": 0, "b": 0, "g": 0}
	for i in holder.get_children():
		if i.stats.color in "rgb":
			temp[i.stats.color] += i.stats.rank
	return temp

func update_label(count, sum):
	card_data_holder.text = "#" + " " + str(count) + " \n+ " + (str(sum) if madness == 0 else str(sum) + " +" +  str(madness))

#helper
func update_log(what):
	var lines = (logger.text + what).split("\n")
	logger.text = ""
	# If there are more than 16 lines, keep only the most recent 16
	if lines.size() > 16:
		lines = lines.slice(lines.size() - 16)
	logger.text ="\n".join(lines)

func reroll():#Reroll allows the bypass of scripted events. 
	for i in action_holder.get_children(): #return all played to hand
		i._on_button_2_pressed() #return to hand
	if day + tod / 4.0 > 2.40:
		madness += 1
		update_log("I try to figure out what to do.\n")
		update_log("It takes quite a bit of brainpower.\n")
	new_turn([], true) #create new actions without ticking time track. 

func death_screen(message):
	var tw = create_tween()
	tw.tween_property(board, "modulate", Color.BLACK, 1.0)
	await tw.finished
	tw.stop()
	board.modulate = Color.WHITE
	var temp = load("res://Scenes/quote_screen.tscn")
	var new_child = temp.instantiate()
	new_child.set_meta('message', message)
	board.add_child(new_child)

func proc_card_effects(card_name, parameters, which): #really inefficient way of producing card effects
	for i in action_holder.get_children(): #return all played to hand
		if i == which: #pass for the actually used action
			continue
		i._on_button_2_pressed() #return to hand
	if RandomNumberGenerator.new().randf() < madness / 20.0: #trigger madness
		update_log("Whilst trying to go about your daily business, it all goes dark suddenly.\n")
		update_log("When you wake up, you have no clue what's going on. \n")
		update_log("You must be going insane, and you have no way of stopping it. \n")
		draw([["g", 4], ["r", 4], ["b", 4], ["g", 5], ["r", 5], ["b", 5],["g", 6], ["r", 6], ["b", 6]])
		madness = 0
	else:
		update_log(Array(tooltip_data[card_name].split('\n'))[0] + '\n')
		match card_name:
			#note that parameters is double nested, which is annoying but allows calculations for multiple parameters. 
			"talk to polonius": #does nothing
				for i in parameters[0]:
					draw([], i.stats) #redraw all cards used. 
			"talk to horatio": #the benefit is that you get to discard two low ranking cards. 
				madness = min(-1, madness - 2)
			"talk to claudius": #turn any grief cards played into wrath of equal rank
				for i in parameters[0]:
					draw([], {"color": "r", "rank": i.stats.rank})
			"talk to gertrude": #draw a grief card of rank 2-4. 
				draw([["b", 2], ["b", 3], ["b", 4]])
			"reminisce": #draw a blue or gray card of rank 2-3. 
				draw([["b", 2], ["b", 3], ["g", 2], ["g", 3]])
			"cry": #draw a gray card of rank 3+
				draw([["g", 3], ["g", 4], ["g", 5], ["g", 6]])
			"channel": #converts the second card to the first card
				for i in range(2):
					draw([], parameters[0][0].stats)
			"conviction of wrath": #draw a conviction
				draw([], {"color": "a", "rank": 4})
			"conviction of grief": #draw a conviction
				draw([], {"color": "a", "rank": 4})
			"dwell": #draw a motivation
				draw([], {"color": "a", "rank": 2})
			"soliloquize": #draw two cards of rank 2-4 of the same suit
				var temp = randf()
				if temp > 0.60:
					for i in range(2):
						draw([["r", 2], ["r", 3], ["r", 4]])
				elif temp > 0.20:
					for i in range(2):
						draw([["b", 2], ["b", 3], ["b", 4]])
				else:
					for i in range(2):
						draw([["g", 2], ["g", 3], ["g", 4]])
			"revelation": #does nothing. Benefit is that you discard those grays.
				pass
			"desperation": #draw 6 red cards and 2 gray cards. This is very dangerous
				for i in range(6):
					draw([["r", 2], ["r", 3], ["r", 4], ["r", 5], ["r", 6]])
				for i in range(2):
					draw([["g", 2], ['g', 3], ['g', 4], ['g', 5], ['g', 6]])
			"frustration": #draw red card of rank +1
				for i in parameters[0]:
					draw([],{"color": "r", "rank": min(i.stats.rank +1 , 6)})
			"meditation": #convert played cards to rank 2
				for i in parameters[0]:
					draw([],{"color": i.stats.color, "rank": 2})
			"spirit communion": #does nothing. benefit is you discard grays. 
				pass
			"talk to ophelia": #draw blue card of rank +1
				for i in parameters[0]:
					draw([],{"color": "b", "rank": min(i.stats.rank +1 , 6)})
			"purge": #discard a card and draw an apathy
				draw([["g", 2], ["g", 3], ["g", 4]])
			"lament": #play an apathy. Draw a grief card of rank 2, 4, or 6. 
				draw([["b", 2], ["b", 4], ["b", 6]])
			"self hatred": #play four apathies. Draw four equivalent wraths and gain 2 madness
				madness += 2
				for i in parameters[0]:
					draw([], {"color": "r", "rank": i.stats.rank})
			"act": #"pretend" to be mad, and draw a card.
				madness += 1
				GLOBAL.draw([['r', 2], ['r', 3], ['r', 4], ['r', 5], ['r', 6], ['g', 2], ['g', 3], ['g', 4], ['g', 5], ['g', 6], ['b', 2], ['b', 3], ['b', 4], ['b', 5], ['b', 6]])
			"scheme": #draw a motivation
				GLOBAL.draw([], {"color": "a", "rank": 2})
			
		if RandomNumberGenerator.new().randf() < 0.02 * count_type()["b"]:
			#chance to discard
			var temp = holder.get_children()[randi_range(0, holder.get_child_count() -1)]
			update_log("I am lost in my Grief. \n")
			update_log("It takes a while to regain my senses.\n")
			temp.discard()
				
	#trigger new turn
		
	new_turn()
	#Increase madness every turn
	if day > 2 or (day == 2 and tod > 1):
		madness += 1
	#Draw a card of rank IV every turn. 
	#PASSIVE DAY EVENTS HANDLED HERE
	match day: #Triggers at end of individual turns
		2: #Feign Madness starts. 
			if tod == 1:
				update_log("Claudius is getting suspicious of me. \n")
				update_log("I better start acting insane...\n")
				update_log("From now on, Madness may accrue.\n")
				update_log('Madness confers a chance for an action to fail.\n')
				
		6: #Play within play. Early Act III ->day VI
			if tod == 0:
				update_log("I rethink what the ghost has said to me...\n")
				update_log("I devise a devious plan to prove Claudius guilty...\n")
			if tod == 3: 
				update_log("This evening, I put on the play.\n")
				update_log("Having proved Claudius guilty, I plan my next move.\n")
				update_log("Convert all Apathy cards to Wrath:\n")
				for i in holder.get_children():
					if i.stats.color == "g":
						draw([], {"color": 'r', "rank": i.stats.rank})
						i.discard()
	if check_win():
		death_screen("VICTORY!")
	
	check_death()
	#Trigger passive emotional effects. Not mutually exclusive. 
	
	#trigger the textoption events
	if [day, tod] in textoptions.keys():
		var temp = load("res://Scenes/text_option.tscn")
		var new_child = temp.instantiate()
		var key = [day, tod]
		new_child.set_meta('code', textoptions[key])
		board.add_child(new_child)
	#passive turn-end drawing stuff. Will re-implement when I get the chance
	#draw([["r", 4], ["b", 4], ["g", 4]])
	
	summate() #considers the ranks of discarded cards; they will NOT count against you.

func check_death():
	var temp = count_type()
	if temp.r+temp.g+temp.b+madness > hamlet_stats.sum:
		death_screen("MENTAL COLLAPSE")
	elif holder.get_child_count() > hamlet_stats.count:
		death_screen("MENTAL OVERLOAD")
	elif day == 10 and tod == 3:
		death_screen("OUT OF TIME")
		

func summate(mod = 0): #recalculate sum and count of cards in hand. 
	var count = holder.get_child_count()
	var sum = 0
	for i in holder.get_children():
		if i.discarding:
			continue
		sum += i.stats.rank
	sum -= mod
	update_label(count, sum)
	check_death()

func start_game():
	#reset variables
	done_actions = []
	hamlet_stats = {"count": 15, "sum": 42, "reroll": 3}
	var game_board = game.instantiate()
	main.add_child(game_board)
	for i in [{"color": "b", "rank": 2}, {"color": "b", "rank": 3}, {"color": "g", "rank": 4}, {"color": "g", "rank": 2}, {"color": "g", "rank": 3}]: #initial hand
		draw([], i, true)
	new_turn(["revelation", "revelation", "revelation"]) #the game opens with three revelations. This is a scripted event. 
	card_data_holder.text = "# 3\n+ 10"
	summate()

func do_action(action_name):
	#All action effects are NOT displayed in game. They must be implied. 
	match action_name:
		#Day 4 event: The Arrival of R and G
		"Question them": #question Rncrtz and Gdnsrn
			#draw a motivation if you have 2 or less Apathy. 
			update_log("I question my old friends, and find their employer.\n")
			update_log("It turns out Claudius himself hired them to observe me.\n")
			
			if count_type()["g"] <= 2:
				draw([["a", 2]])
				update_log("This event has given me Motivation to take action.\n")
			else:
				update_log("My Apathy prevents me from doing anything.\n")
		"Ignore them": #ignore them
			update_log("My old friends would never spy on me.\n")
			update_log("My gut is uneasy though. It's supicious.\n")
			for i in range(2): #draw 2 apathy cards
				draw([["a", 2], ["a", 3], ["a", 4], ["a", 5], ["a", 6]])
		#Day 6 event: Try to kill Claudius
		"Kill him": 
			update_log("I try to kill him in his prayers...\n")
			update_log("I try to kill him, but I just can't.\n")
			update_log("I must wait for a more opportune time.\n")
			update_log("(No effect)\n")
		"Let him be":
			update_log("I feel uneasy, but I'm sure this is the right choice...\n")
			update_log("(No effect)\n")
		#Day 8 event: Exile to England
		"Accept it":
			update_log("I accept my exile to England.\n")
			update_log("After an uneventful day, I return to Denmark.\n")
			update_log("Having learnt that Claudius has sent a letter trying to execute me has allowed me to finally pull myself together.\n")
			draw([["a", 2]]) #draw a motivation
			for i in range(3):
				new_turn()
		"Reject it":
			update_log("The circumstances are very suspicious.\n")
			update_log("I REFUSE to go to England.\n")
			update_log("Claudius is getting ver suspicious of me.\n")
			update_log("I must act more mad...\n")
			madness += 3
		#Day 9 event: Graveyard
		"Keep eavesdropping": 
			update_log("Claudius must be here to trick me.\n")
			update_log("I leap out, and I confront the gravediggers.\n")
			update_log("They hand me a skull, none other than that of Yorick, my late jester.\n")
			update_log("How little he could have done to prevent this fate!.\n")
			update_log("His jokes and mirth can no longer help him now.\n")
			update_log("It is clear. I will make Claudius like the skull in my hands!\n")
			update_log("(Discard every Apathy. Draw a Wrath card of rank VI)\n")
			for i in holder.get_children():
				if i.stats.color == "g":
					i.discard()
			draw([["r", 6]])
		"Go to the royals":
			update_log("This can be no false alarm.\n")
			update_log("I go there, and the grave is that of Ophelia.\n")
			update_log("Apparently, she died of drowning in a fit of madness.\n")
			update_log("Is that Laertes I see, claiming of 'love'?\n")
			update_log("Pah! Forty thousand times his love could not equal mine.\n")
			update_log("I done more for the lady than he could dream of!\n")
			update_log("(Replace all cards in hand with Wrath)\n")
			for i in holder.get_children():
				i.discard()
				draw([["r", i.stats.rank]], null, true) 
			
#Notes: Any extra stuff I thought up goes here.
#Extra effects of having many cards:
	#Wrath: 2% per rank to uprank by +1 (+2 if is Wrath)
func end_game():
	board.queue_free()
	main.visible = true
