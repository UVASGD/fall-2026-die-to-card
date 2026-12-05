class_name DiceData
extends Resource

## Shared die definition used by playsets and combat dice.

@export var values : Array = [1,2,3,4,5,6]
@export var weights : Array = [] # floats from 0-1
@export var luck : float = 0# -1 <= x <= 1
@export var color : Dice.COLOR # color goes into specified color slot

var sides = len(values)
var rolled_number : int
var used : bool = false
var hasWeights = len(weights) != 0

func get_roll_index(lucky: bool = false) -> int:
	if values.is_empty():
		push_error("A die must have at least one value.")
		return -1

	var use_weights := not weights.is_empty()
	if use_weights:
		if weights.size() != values.size():
			push_error("Die weights must have the same number of entries as values.")
			return -1
		var weight_total := 0.0
		for weight in weights:
			if weight < 0:
				push_error("Die weights cannot be negative.")
				return -1
			weight_total += weight
		if abs(weight_total - 1.0) >= 0.05:
			push_error("Die weights must sum to 1.")
			return -1

	var probabilities: Array[float] = []
	var total_probability := 0.0
	for index in values.size():
		var probability: float = weights[index] if use_weights else 1.0 / values.size()
		if lucky and values.size() > 1:
			var max_tilt := 2.0 / (values.size() * (values.size() - 1))
			probability += clampf(luck, -1.0, 1.0) * max_tilt * (index - (values.size() - 1) / 2.0)
		probability = maxf(probability, 0.0)
		probabilities.append(probability)
		total_probability += probability

	if total_probability <= 0.0:
		push_error("Die probabilities must have a positive total.")
		return -1

	var roll := randf() * total_probability
	var cumulative_probability := 0.0
	for index in probabilities.size():
		cumulative_probability += probabilities[index]
		if roll < cumulative_probability:
			return index
	return probabilities.size() - 1

func roll_value(lucky: bool = false) -> Variant:
	var index := get_roll_index(lucky)
	if index < 0:
		return null
	return values[index]
