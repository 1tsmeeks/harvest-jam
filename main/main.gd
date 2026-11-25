class_name Main
extends Node2D

static var eventBus: EventBus = EventBus.new()
var currentBalance: int
var maxBalance: int
var rolls: int
var blind: int

# Called when the node enters the scene tree for the first time.
func _ready():
	newGame()

func newGame():
	currentBalance = 0
	maxBalance = 0
	rolls = 1
	blind = 0
	get_node("Board").initBoard()
