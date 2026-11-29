extends Control

signal rowOrColumnLocked(rowOrColumn: bool, index: int )
# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("%VerticalLock/Button").connect("pressed",func(): onButtonPressed(false))
	get_node("%HorizontalLock/Button").connect("pressed",func(): onButtonPressed(true))
func onRoundStart():
	var main: Main = get_parent()
	get_node("%Blind").text = str(main.blind)
	get_node("slotmachinething").setRolls(1)
	get_node("%CurrentBalanceLabel").text = str(main.currentBalance)
	get_node("%HorizontalLock/Button").text = str(main.lockedAxisCost)
	get_node("%HorizontalLock/Button").text = str(main.lockedAxisCost)
	get_node("%CurrentRoundContainer/MoneyGained").text = "0"
	get_node("%CurrentRoundContainer/Multiplier").text = "0"

func onButtonPressed(rowOrColumn: bool):
	var value: int
	if rowOrColumn:
		value = get_node("%HorizontalLock/SpinBox").Value
	else:
		value = get_node("%HorizontalLock/SpinBox").Value
	rowOrColumnLocked.emit(rowOrColumn,value - 1)
