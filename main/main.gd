class_name Main
extends Node2D

var currentBalance: int
var rounds: int
var rolls: int
var blind: int
var currentRoundEarnings: int
var turnsLeft: int
var lockedAxis: Array[Array]
var lockedAxisCost: int
# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("UI/SlotMachine/StandLever").connect("pressed", onStand)
	get_node("UI/SlotMachine/Buttons/HitButton").connect("pressed",onHit)
	get_node("UI/SlotMachine").connect("rowOrColumnLocked",onAxisLocked)
	newGame()

func newGame():
	currentBalance = 500
	rounds = 1
	
	get_node("Board").initBoard()
	roundStart()

func roundStart():
	var principle: int = 500
	var interestRate: float = 0.05
	print("RoundStart")
	turnsLeft = 3
	lockedAxisCost = int(100 * pow(1 + interestRate,rounds - 1)) # 1 is the principle
	blind = int(principle * pow(1 + interestRate,rounds - 1))
	get_node("UI").onRoundStart()
	turnStart()
func roundEnd():
	print("roundEnd")
	if  currentRoundEarnings < blind:
		gameOver()
		return
	else:
		rounds += 1
		roundStart()
	
func onHit():
	if rolls < 5:
		rolls += 1
		get_node("Board").onHit()
		get_node("UI").onHit()
		
func turnStart():
	rolls = 1
	lockedAxis.clear()
	lockedAxis.append([])
	lockedAxis.append([])
	get_node("Board").onTurnStart()
	get_node("UI").onTurnStart()
	
	#hand control to ui
func turnEnd():
	turnsLeft -= 1
	get_node("UI").onTurnEnd()
	await get_node("Board").onTurnEnd()
	if turnsLeft <= 0 || currentRoundEarnings > blind:
		roundEnd()
	else:
		turnStart()
	
func onStand():
	var board: Board = get_node("Board")
	var turnEarnings: int
	for i in range(rolls):
		var rowsAndColumns: Array[int] = [randi_range(0,5),randi_range(0,3)]
		
		while lockedAxis[0].has(rowsAndColumns[0]):
			rowsAndColumns[0] = randi_range(0,board.boardDimenstions.x)
		while lockedAxis[1].has(rowsAndColumns[1]):
			rowsAndColumns[1] = randi_range(0,board.boardDimenstions.y)
		await get_node("UI/SlotMachine").onStand(rowsAndColumns)
		turnEarnings = await board.onStand(rowsAndColumns)
		await get_tree().create_timer(0.5).timeout
		if turnEarnings == -1:
			print("busted")
			break
		else: 
			currentBalance += turnEarnings
			currentRoundEarnings += turnEarnings
		get_node("UI").onRoll(rolls - (i + 1))
	await turnEnd()

func onAxisLocked(axis: bool, index: int):
	if !lockedAxis[int(axis)].has(index) && currentBalance >= lockedAxisCost:
		lockedAxis[int(axis)].append(index)
		blind += lockedAxisCost
		currentBalance -= lockedAxisCost
		get_node("%CurrentBalance").text = str(currentBalance)
		get_node("Board").onAxisLocked(axis,index)


func gameOver():
	print("Game Over")
