class_name Main
extends Node2D

var currentBalance: int
var maxBalance: int
var rounds: int
var rolls: int
var blind: int
var turnsLeft: int
var lockedAxis: Array[Array]
var lockedAxisCost: int
# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("UI/slotmachinething/StandLever").connect("pressed", onStand)
	get_node("UI/slotmachinething/HitButton").connect("pressed",onHit)
	get_node("UI/slotmachinething").connect("rowOrColumnLocked",onAxisLocked)
	newGame()

func newGame():
	currentBalance = 0
	maxBalance = 0
	rounds = 1
	lockedAxis.clear()
	lockedAxis.append([])
	lockedAxis.append([])
	get_node("Board").initBoard()
	roundStart()

func roundStart():
	if turnsLeft == 0:
		turnsLeft = 3
		rounds += 1
	rolls = 1
	blind = randi_range(10,100)# put actually equation for this
	get_node("Board").onRoundStart()
	get_node("UI").onRoundStart()
func roundEnd():
	turnsLeft -= 1
	await get_node("Board").onRoundEnd()
func onHit():
	if rolls < 5:
		rolls += 1
		get_node("Board").onHit()
		
	
func onStand():
	print(rolls)
	var board: Board = get_node("Board")
	var earnings: int
	for i in range(rolls):
		var rowsAndColumns: Array[int] = [randi_range(0,5),randi_range(0,3)]
		
		while lockedAxis[0].has(rowsAndColumns[0]):
			rowsAndColumns[0] = randi_range(0,board.boardDimenstions.x)
		while lockedAxis[1].has(rowsAndColumns[1]):
			rowsAndColumns[1] = randi_range(0,board.boardDimenstions.y)
		await get_node("UI/slotmachinething").onStand(rowsAndColumns)
		earnings = await board.onStand(rowsAndColumns)
		await get_tree().create_timer(0.5).timeout
		if earnings == -1:
			print("busted")
			break
		else: 
			currentBalance += earnings
			if  currentBalance > maxBalance:
				maxBalance = currentBalance
	if turnsLeft <= 0 && earnings < blind:
		gameOver()
		return
	else:
		await roundEnd()
		roundStart()
func onAxisLocked(axis: bool, index: int):
	if !lockedAxis[int(axis)].has(index):
		lockedAxis[int(axis)].append(index)
		blind += lockedAxisCost

func gameOver():
	print("Game Over")
