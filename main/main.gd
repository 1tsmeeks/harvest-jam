class_name Main
extends Node2D

var currentBalance: int
var maxBalance: int
var rolls: int
var blind: int

# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("UI/slotmachinething/StandLever").connect("pressed", onStand)
	newGame()

func newGame():
	currentBalance = 0
	maxBalance = 0
	rolls = 1
	blind = 0
	get_node("Board").initBoard()

func roundStart():
	rolls = 1
	blind = randi_range(100,1000)# put actually equation for this


func onStand():
	var rowsAndColumns: Array[int] = [randi_range(0,5),randi_range(0,3)]
	get_node("UI/slotmachinething").onStand(rowsAndColumns)
	var earnings: int = get_node("Board").onStand(rowsAndColumns)
	if earnings == -1:
		return
	elif earnings < blind:
		return
	else: 
		currentBalance += earnings

