class_name Dice
extends Control

@export var destinations: Array[Control]
@export var drag_layer: Control
@export var die_data: DiceData

#var die = load()
@onready var draggable_element: Control = $draggable_element

# things
var values : Array
var weights : Array
var luck : float
var color : COLOR

var sides: int = len(values)
var rolled_number : int
var used : bool
var hasWeights = len(weights) != 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draggable_element.destinations = destinations
	draggable_element.drag_layer = drag_layer
		#$die.global_position = slot.global_position
	values = die_data.values
	weights = die_data.weights
	luck = die_data.luck
	color = die_data.color
	used = die_data.used
	assert(len(weights) == len(values) or not hasWeights, 
		("You must have the same number of weights and values on a die." + toString()))
	assert(not hasWeights or abs(weights.reduce(func(accum, weight): return accum + weight) - 1) < 0.05, 
		("Die weights must sum to 1." + toString()))
	

enum COLOR {
	RED, # 0
	YELLOW, # 1
	BLUE, # 2
	NONE
}

### 																			value/weight setters
func set_values_as_range(min:int,max:int,excluded_values: Array = []):
	values = range(min,max)
	for val in excluded_values:
		values.erase(val)
	sides = len(values)
	if hasWeights and len(weights) != len(values):
		push_error("Please ensure dice have the same number of weights and values")

func set_weights(_weights: Array):
	var dnhw = len(_weights) == 0 # does not have weights
	assert(dnhw or len(_weights) == sides, "Must have empty weights or as many weigths as values")
	weights = _weights
	hasWeights = !dnhw

func set_values(_values: Array):
	assert(len(_values) > 0, "Please have at least one side on the die.")
	values = _values
	sides = len(values)
	if hasWeights and len(weights) != len(values):
		push_error("Please ensure dice have the same number of weights and values")

func getIntervalNotation():
	var arr = getTupleIntervals()
	var str = ""
	for _int in arr:
		if _int[0] == _int[1]:
			str += str(_int[0]) + ", "
		else:
			str += str(_int[0]) + "-" + str(_int[1]) + ", "
	return str.left(len(str)-2)

func dist(a,b):
	return sqrt(a**2 + b ** 2)
func getTupleIntervals():
	var v = values.duplicate()
	v.sort()
	var MAX = max(v)
	var max: int = -1
	var min: int = -1
	var n = 0
	var intervals = []
	for i in range(len(v)):
		if min == -1:
			min = v[i]
		elif dist(v[i],v[i-1]) > 1:
			max = v[i-1]
			var _int = [min,max]
			intervals.append(_int)
			min = v[i]
	intervals.append([min,MAX])
	return intervals
			
			

func getNthValue(n): # returns from the n-1th index of values: starts at 1.
	return values[n-1]
###										rolling functions
func roll():
	rolled_number = randi_range(1,sides)
	used = true
	return getNthValue(rolled_number)

func weighted_roll():
	var roll: float = randf()  # 0.0 <= roll < 1.0
	var cumulative: float = 0.0

	for x in range(1, sides + 1):
		var probability: float = 1 / sides
		cumulative += probability

		if roll < cumulative:
			return getNthValue(x)
	
	return sides #fallback

func lucky_roll(): #uses a calculus-esque approach to tilt probabilities towards one side or the other
	var max_tilt: float = 2/(sides**2 - sides) # maximum absolute tilt such that integral from 1 to sides of side probabilities = 100% and all positive
	var tilt = luck * max_tilt;
	var roll: float = randf()  # 0.0 <= roll < 1.0
	var cumulative: float = 0.0

	for x in range(1, sides + 1):
		var probability: float = tilt * (x - (sides + 1) / 2) + 1 / sides
		cumulative += probability

		if roll < cumulative:
			return getNthValue(x)
	
	return sides #fallback

func use(lucky: bool = false):
	if lucky:
		return lucky_roll()
	return roll()

func toString():
	var s = ("Dice: \nValues: " + str(values) + "\nWeights: " + str(weights) + 
				"\n Sides: " + str(sides) + "\n Luck: " + str(luck) + "\n Color: "
				+ str(color))
	return s
func getHash(): #probably useless
	hash(str(values) + str(weights) + str(luck) + str(color))

func canGoInSlot(slot: Control):
	var col = slot.get("color")
	if col == null or col == COLOR.NONE:
		return true
	return col == color
	
