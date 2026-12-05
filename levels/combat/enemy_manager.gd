extends Node
class_name EnemyManager

### Manages the enemy in combat (the brain of the enemy is here)
## Most functions in here are going to be run through CombatManager when it's the enemy's turn

#needs to be between 0 and 1, the higher the number the more "intelligent" plays are done
@export var enemy_difficulty : float = 0.5
@export var enemy_reserves_max : int = 10
@export var enemy_health_max : int = 10

var enemy_cards : Array[ActionCard] = []
var enemy_units : Array[UnitData] = []
var enemy_dice : Array = [] #TODO: fill in this with the dice system

#region in-game state management
var deck : Array[ActionCard]
var discard : Array[ActionCard]
var hand : Array[ActionCard]
#endregion

func prep_enemy(cards : Array[ActionCard], units : Array[UnitData], dice : Array):
	enemy_cards = cards
	for i : UnitData in units:
		var enemy_data : UnitData = i.duplicate(true)
		enemy_data.is_enemy = true
		enemy_units.append(enemy_data)
	enemy_units = units
	enemy_dice = dice

#runs the deploy phase for the enemy
func enact_deploy():
	var available_units : Array[UnitData] = enemy_units.duplicate()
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
			#sorting by number (to make placing in the front/back simple!)
			for i : Array in placement_spots.keys():
				i.sort()
			
			var unit : Unit = (load(s_unit.unit_uid) as PackedScene).instantiate()
			
			#calculating if enemy gambles or uses their brain (based on difficulty)
			var r : float = randf()
			if r > enemy_difficulty:
				var p_ray : Array[Vector2i] = placement_spots.get(randi_range(0,placement_spots.keys().size()))
				pos = p_ray.pick_random()
			else:
				var calculation : Array[int] = calculate_board()
				var c_keys : Array[int]
				c_keys = calculation
				if support: #for going backwards through the weights (away from line of fire)
					c_keys.sort_custom(func(a,b): return a < b)
				for i in c_keys:
					if placement_spots.has(i):
						var placement_options : Array[Vector2i] = placement_spots.get(i)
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
	pass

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
