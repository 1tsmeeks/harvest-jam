class_name Main
extends Node2D

var currentBalance: int
var maxBalance: int
var rounds: int
var rolls: int
var blind: int

# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("UI/slotmachinething/StandLever").connect("pressed", onStand)
	get_node("UI/slotmachinething/HitButton").connect("pressed",onHit)
	newGame()

func newGame():
	currentBalance = 0
	maxBalance = 0
	rolls = 1
	rounds = 0
	blind = randi_range(10,100)# put actually equation for this
	get_node("Board").initBoard()

func roundStart():
	rounds += 1
	rolls = 1
	blind = randi_range(10,100)# put actually equation for this
	get_node("Board").onRoundStart()
	get_node("UI").onRoundStart(blind,currentBalance,rounds)
func roundEnd():
	await get_node("Board").onRoundEnd()
func onHit():
	if rolls < 5:
		rolls += 1
		get_node("Board").onHit()
		
	
func onStand():
	print(rolls)
	var board: Board = get_node("Board")
	for i in range(rolls):
		var rowsAndColumns: Array[int] = [randi_range(0,5),randi_range(0,3)]
		if board.lockedrowcolumn.size() > 0:
			while board.lockedrowcolumn[0].has(rowsAndColumns[0]):
				rowsAndColumns[0] = randi_range(0,board.boardDimenstions.x)
			while board.lockedrowcolumn[1].has(rowsAndColumns[1]):
				rowsAndColumns[1] = randi_range(0,board.boardDimenstions.y)
		get_node("UI/slotmachinething").onStand(rowsAndColumns)
		var earnings: int = await board.onStand(rowsAndColumns)
		await get_tree().create_timer(0.5).timeout
		if earnings == -1:
			print("busted")
			#break
		else: 
			currentBalance += earnings
			if  currentBalance > maxBalance:
				maxBalance = currentBalance
	await roundEnd()
	roundStart()
	#if currentBalance < blind:
	#	gameOver()
	#else:
	#	await roundEnd()
	#	roundStart()
func gameOver():
	print("Game Over")
