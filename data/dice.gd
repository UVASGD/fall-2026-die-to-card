class_name DiceData
extends Resource


#
# dice goes to both troops and door
# type matters for card slots
#
### DICE REQUIRES A DICE CONTAINER (preferably a 
#



@export var values : Array = [1,2,3,4,5,6]
@export var weights : Array = [] # floats from 0-1
@export var luck : float = 0# -1 <= x <= 1
@export var color : Dice.COLOR # color goes into specified color slot

var sides = len(values)
var rolled_number : int
var used : bool = false
var hasWeights = len(weights) != 0
