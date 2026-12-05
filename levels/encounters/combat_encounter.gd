class_name CombatEncounter
extends Encounter

### Parent class for combat encounter resources
## to create a new combat encounter, make a resource inheriting from this script

@export var terrain_map : TerrainMap
@export var enemy_playset : Playset
@export var enemy_health : int = 10
##needs to be between 0 and 1, the higher the number the more "intelligent" plays are done
@export var enemy_difficulty : float
@export var enemy_reserves : int = 10
