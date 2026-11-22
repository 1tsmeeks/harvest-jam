extends Node2D

static var eventBus: EventBus = EventBus.new()
var currentBalance: int
var maxBalance: int
var rolls: int
var blind: int
var lockedrowcolumn: Array[Array]
# Called when the node enters the scene tree for the first time.
func _ready():
	newGame()

func newGame():
	currentBalance = 0
	maxBalance = 0
	rolls = 0
	blind = 0
	lockedrowcolumn.clear()
	get_node("Board").initBoard()


func calulateEarnings() -> int: 
	var totalEarnings: int = 0
	var multiplier: int = 1
	var newEarnings: int = 0
	var board: Board = get_node("Board")
	for i in range(rolls):
		var row : int = randi_range(0,board.boardDimenstions.x)
		var column : int  = randi_range(0,board.boardDimenstions.y)
		while lockedrowcolumn[0].has(row):
			row = randi_range(0,board.boardDimenstions.x)
		while lockedrowcolumn[1].has(column):
			column = randi_range(0,board.boardDimenstions.y)
		var selectedCards : Array = board.cardsArray.filter(func(n): return (n.position.y / board.boardDimenstions.y) == row || (n.position.x / board.boardDimenstions.x) == column)
		if selectedCards.any(func(n): return n.CardType == Cards.CardType.Bust):
			return -1;
		var multCards : Array = selectedCards.filter(func(n): return n.CardType == Cards.CardType.Multiplier)
		var addCards : Array = selectedCards.filter(func(n): return n.Cards == Cards.CardType.Adder)
		for card in multCards:
			multiplier *= card.value
		for card in addCards:
			newEarnings += card.value
		totalEarnings += newEarnings * multiplier
	return totalEarnings
