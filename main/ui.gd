extends Control

signal rowOrColumnLocked()
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.
func onRoundStart(blind: int, currentBalance: int, round: int ):
	get_node("Blind").text = str(blind)
	get_node("slotmachinething").setRolls(1)
	get_node("CurrentBalanceLabel").text = str(currentBalance)
func initUI():
	get_node("slotmachinething").setRolls()
