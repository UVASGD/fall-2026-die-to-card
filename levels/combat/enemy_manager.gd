extends Node
class_name EnemyManager

### Manages the enemy in combat (the brain of the enemy is here)
## Most functions in here are going to be run through CombatManager when it's the enemy's turn

var enemy_cards : Array[ActionCard] = []
var enemy_units : Array[UnitData] = []
var enemy_dice : Array[DiceData] = []

#region in-game state management
var deck : Array[ActionCard]
var discard : Array[ActionCard]
var hand : Array[ActionCard]
#endregion

func prep_enemy(cards : Array[ActionCard], units : Array[UnitData], dice : Array[DiceData]):
	enemy_cards = cards
	enemy_units.clear()
	for i : UnitData in units:
		var enemy_data : UnitData = i.duplicate(true)
		enemy_data.is_enemy = true
		enemy_units.append(enemy_data)
	enemy_dice = dice.duplicate()
	deck = enemy_cards
	deck.shuffle()

#runs the deploy phase for the enemy
func enact_deploy():
	var available_units : Array[UnitData] = enemy_units.duplicate(true)
	while CombatManager.enemy_reserves > 0 and not available_units.is_empty():
		var s_unit : UnitData = available_units.pick_random()
		if s_unit.cost > CombatManager.enemy_reserves:
			available_units.erase(s_unit)
		else:
			var pos : Vector2 = Vector2.INF
			
			#if the unit should be placed in the front row, or not
			var front : bool
			#if the unit should be placed in line of fire, or away from it
			var support : bool
			
			match s_unit.unit_class:
				Unit.UNIT_CLASS.HEALER:
					front = false
					support = true
				_:
					front = true
					support = false
			
			#grabbing all possible placement locations
			#NOTE: placement_spots is [row#,[coords,coords,...]] format
			#NOTE: the [coords,coords,...] array is sorted from left to right coord position
			var placement_spots : Dictionary[int,Array] = {}
			for i in CombatManager.combat_grid.terrain_grid:
				for j : CombatTile in i:
					if j.territory == CombatTile.TERRITORY.ENEMY and not CombatManager.combat_grid.unit_grid.has(j.coords):
						var row_spots : Array = placement_spots.get(j.coords.y,[])
						row_spots.append(j.coords)
						placement_spots[j.coords.y] = row_spots
			if placement_spots.is_empty():
				print("ran out of spaces to place units!")
				return
			#sorting by number (to make placing in the front/back simple!)
			for i : Array in placement_spots.values():
				i.sort()
			
			var unit : Unit = (load(s_unit.unit_uid) as PackedScene).instantiate()
			unit.unit_data = s_unit.duplicate(true)
			
			#calculating if enemy gambles or uses their brain (based on difficulty)
			var r : float = randf()
			if r > CombatManager.enemy_difficulty:
				var p_options : Array = []
				for i in placement_spots.keys():
					p_options.append(i)
				var p_ray : Array = placement_spots.get(p_options.pick_random())
				pos = p_ray.pick_random()
			else:
				var calculation : Array[int] = calculate_board()
				var c_keys : Array[int]
				c_keys = calculation
				if support: #for going backwards through the weights (away from line of fire)
					c_keys.sort_custom(func(a,b): return a < b)
				for i in c_keys:
					if placement_spots.has(i):
						var placement_options : Array = placement_spots.get(i)
						if not placement_options.is_empty():
							if front:
								pos = placement_options.pop_front()
							else:
								pos = placement_options.pop_back()
			if pos == Vector2.INF:
				assert(pos != Vector2.INF,"pos in enemy manager was not provided, default value was held")
				return
			if not CombatManager.enemy_deploy(pos,unit):
				assert(false,"enemy_deploy failed (called from enemy manager)")
				return

#runs the command phase for the enemy
func enact_command():
	var available_units : Array[Unit]
	var available_dice: Array[DiceData] = enemy_dice.duplicate()
	for i : Unit in CombatManager.combat_grid.unit_grid.values():
		if i.unit_data.is_enemy:
			if i.unit_data.intent_slots > i.intent_actions.size():
				available_units.append(i)
	draw_cards(5)
	for i in range(hand.size()):
		var selected_card : ActionCard = hand.pick_random()
		var p_units : Array[Unit] = available_units.duplicate(true)
		p_units.shuffle()
		for j : Unit in p_units:
			if j.unit_data.unit_class == selected_card.card_class:
				var available_actions: Array[CardAction] = []
				for k in selected_card.actions.values():
					if k.diceslot.is_empty() or _find_matching_die(k, available_dice) != null:
						available_actions.append(k)
				if not available_actions.is_empty():
					var selected_action: CardAction = available_actions.pick_random()
					var resolved_action: CardAction = selected_action.duplicate(true)
					var die: DiceData = _find_matching_die(selected_action, available_dice)
					if die != null:
						var roll: Variant = die.roll_value()
						if roll == null:
							continue
						resolved_action.value += int(roll)
						available_dice.erase(die)
					if j.set_intents([resolved_action]) and j.unit_data.intent_slots <= j.intent_actions.size():
						available_units.erase(j)
				break
		discard_card_from_hand(selected_card)
	discard_hand() #just in case discard anything that's left over

func _find_matching_die(action: CardAction, dice: Array[DiceData]) -> DiceData:
	if action.diceslot.is_empty():
		if dice.is_empty():
			return null
		return dice.pick_random()
	var slot_color: Variant = action.diceslot.get("color", Dice.COLOR.YELLOW)
	if typeof(slot_color) != TYPE_INT or slot_color < Dice.COLOR.RED or slot_color > Dice.COLOR.NONE:
		push_error("Enemy action has an invalid dice slot color.")
		return null
	var required_color: int = int(slot_color)
	for die in dice:
		if die != null and (required_color == Dice.COLOR.NONE or die.color == required_color):
			return die
	return null

#region enemy_drawing_stuff
func draw_cards(num : int):
	for i in num:
		if deck.is_empty():
			refill_deck()
			if deck.is_empty(): #if after refill deck is still empty, break away
				return
		hand.append(deck.pop_front())

func discard_hand():
	for i in hand:
		deck.append(i)
	hand.clear()

func discard_card_from_hand(card : ActionCard):
	discard.append(card)
	hand.erase(card)

func refill_deck():
	for i in discard:
		deck.append(i)
	discard.clear()
	deck.shuffle()
#endregion

#calculating the board to "properly" place things
#NOTE: will be returned in a sorted format BY WEIGHT, NOT BY ROW #
#NOTE: actual weights will not be passed out, just row sorting by weight
func calculate_board() -> Array[int]:
	var final_array : Array[int] = []
	var results : Dictionary[int,int] = {}
	#the math of calculation :)
	for i in CombatManager.combat_grid.grid_size.y:
		results.set(i,0)
	for i : Vector2i in CombatManager.combat_grid.unit_grid.keys():
		var current_row_weight = results.get(i.y)
		var unit : Unit = CombatManager.combat_grid.unit_grid.get(i)
		var add : int = i.y + 1
		match unit.unit_data.unit_class:
			Unit.UNIT_CLASS.HEALER:
				add /= 2
		if unit.unit_data.is_enemy:
			add *= -1
		results.set(i.y,current_row_weight+add)
	#sorting a dictionary, with an array
	var sort_array : Array[Array]
	for i : int in results.keys():
		sort_array.append([i,results.get(i)])
	sort_array.sort_custom(func(a : Array, b : Array): return a.get(1) > b.get(1))
	#actually creating the resulting calculation submission
	for i : Array in sort_array:
		final_array.append(i.get(0))
	return final_array
