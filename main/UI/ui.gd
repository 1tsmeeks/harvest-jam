extends Control

func _ready():
	get_node("HomeButton").pressed.connect(func(): SceneManager.changeScene("res://main-menu/main_menu.tscn"))
func onRoundStart():
	var main: Main = get_parent()
	get_node("InfoPanel/BlindProgressBar").max_value = main.blind
	get_node("%Blind").text = str(main.blind)
	get_node("%CurrentRoundEarnings").text = "0"
	get_node("%Rounds").text = str(main.rounds)
	get_node("SlotMachine/WallLockContainer/LockCost").text = str(main.lockedAxisCost)
func onTurnStart():
	var main: Main = get_parent()
	get_node("SlotMachine").setRolls(1)
	get_node("%TurnsLeft").text = str(main.turnsLeft) + "/3"
	get_node("%CurrentBalance").text = str(main.currentBalance)
	get_node("%CurrentRoundContainer/MoneyGained").text = "0"
	get_node("%CurrentRoundContainer/Multiplier").text = "0"
func onTurnEnd():
	var main: Main = get_parent()
	var tween = create_tween()
	tween.tween_property(get_node("InfoPanel/BlindProgressBar"),"value", main.currentRoundEarnings,2).set_ease(Tween.EASE_OUT)
	#get_node("InfoPanel/BlindProgressBar").value = main.currentRoundEarnings
	get_node("%CurrentRoundEarnings").text = str(main.currentRoundEarnings)
func onHit():
	var main: Main = get_parent()
	get_node("SlotMachine/Rolls").text = str(main.rolls)
func onRoll(rollsleft: int):
	get_node("SlotMachine/Rolls").text = str(rollsleft)
