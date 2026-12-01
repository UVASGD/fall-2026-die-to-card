extends Node
class_name EnemyManager

#needs to be between 0 and 1, the higher the number the more "intelligent" plays are done
@export var enemy_difficulty : float = 0.5

var enemy_cards : Array[ActionCard]
var enemy_units : Array[UnitData]
var enemy_dice : Array

#region in-game state management
var deck : Array[ActionCard]
var discard : Array[ActionCard]
var hand : Array[ActionCard]
#endregion

func prep_enemy(cards : Array[ActionCard], units : Array[UnitData], dice : Array):
	enemy_cards = cards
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
			var pos : Vector2 = Vector2.ZERO
			#if the unit should be placed in the front row, or not
			var front : bool
			match s_unit.unit_class:
				Unit.UNIT_CLASS.HEALER:
					front = false
				_:
					front = true
			#grabbing all possible placement locations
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
			CombatManager.enemy_deploy(pos,unit)

#runs the command phase for the enemy
func enact_command():
	pass

#calculating the board to "properly" place things
func calculate_board() -> Dictionary[int,int]:
	return {}
