class_name Die
extends Resource


#
# dice goes to both troops and door
# type matters for card slots
#
#
#

@export var values : Array = [1,2,3,4,5,6]
@export var weights : Array = [] # floats from 0-1
@export var luck : float = 0# -1 <= x <= 1
@export var color : String; # color goes into specified color slot


var sides = len(values)
var rolled_number : int
var used : bool = false


var hasWeights = len(weights) != 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(len(weights) == len(values), 
		("You must have the same number of weights and values on a die." + toString()))
	assert(abs(weights.reduce(func(accum, weight): return accum + weight) - 1) < 0.05, 
		("Die weights must sum to 1." + toString()))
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
	hash(str(values) + str(weights) + str(luck) + color)
