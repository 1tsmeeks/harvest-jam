class_name Board
extends Node2D

#signal moneyGained(value: int)
signal busted

const boardDimenstions: Vector2i = Vector2i(7,5)
const gridSize: Vector2i = Vector2i(32,48)


var flipTime: float

var adderCardsValues: Array[int]
var multCardsValues: Array[int]
var currentCards: Array[Cards]
var lockCards: Array[Cards]
var cardScene: PackedScene = preload("res://cards/cards.tscn")


func initBoard():
	flipTime = 1.0

func CreateCard(cardtype: Cards.CardType,value) -> Cards:
	var card: Cards = cardScene.instantiate()
	card.cardType = cardtype
	card.value = value
	return card

func generateCardsValue():
	const multCardCount = 10
	const adderCardCount = 55
	multCardsValues.clear()
	adderCardsValues.clear()
	for i in range(multCardCount):
		match i:
			_ when i < 4:
				multCardsValues.append(2)
			_ when i < 7:
				multCardsValues.append(3)
			_ when i < 9:
				multCardsValues.append(4) 
			_:
				multCardsValues.append(5)
	for i in range(adderCardCount):
		match i:
			_ when i < 9:
				adderCardsValues.append(1)
			_ when i < 18:
				adderCardsValues.append(2)
			_ when i < 27:
				adderCardsValues.append(3)
			_ when i < 33:
				adderCardsValues.append(4)
			_ when i < 39:
				adderCardsValues.append(5)
			_ when i < 45:
				adderCardsValues.append(6)
			_ when i < 49:
				adderCardsValues.append(7)
			_ when i < 53:
				adderCardsValues.append(8)
			_ when i < 55:
				adderCardsValues.append(9)
			
func setUpCurrentCards():
	var cardtween = create_tween()
	cardtween.set_parallel()
	
	for container in get_node("CardStacks").get_children():
		if container.name == "CurrentCards" || container.name == "ExhaustCards":
			continue
		print(container.get_child_count())
		for i in range(container.get_child_count()):
			container.get_child(i).call_deferred("reparent",self)
			cardtween.tween_property(container.get_child(i),"position",get_node("CardStacks/CurrentCards").position,0.35).set_delay(i * 0.15)
	await cardtween.finished
	await  get_tree().create_timer(0.5).timeout
	var cardtweenback = create_tween()
	cardtweenback.set_parallel()
	for i in range(currentCards.size()):
		cardtweenback.tween_property(currentCards[i],"position",currentCards[i].boardPosition * gridSize as Vector2,0.35).set_delay(i * 0.05)
	await  cardtweenback.finished
	for i in range(currentCards.size()):
		currentCards[i].FlipCard(1)
	await get_tree().create_timer(0.5).timeout
	for i in range(currentCards.size()):
		currentCards[i].FlipCard(-1)

func fillCardStacks():
	adderCardsValues.shuffle()
	var adderCards : Array[Cards]
	for i in range(32):
		adderCards.append(CreateCard(Cards.CardType.Adder,adderCardsValues.pop_back()))
	currentCards.append_array(adderCards)

	var multCards : Array[Cards]
	multCardsValues.shuffle()
	for i in range(2):
		multCards.append(CreateCard(Cards.CardType.Multiplier,multCardsValues.pop_back()))
	currentCards.append_array(multCards)

	currentCards.append(CreateCard(Cards.CardType.Bust,-1))
	currentCards.shuffle()
	for i in range(boardDimenstions.x):
		for j in range(boardDimenstions.y):
			var card: Cards = currentCards[(i * boardDimenstions.y) + j]
			card.position = Vector2(0,0)
			match card.cardType:
				Cards.CardType.Adder:
					card.position = get_node("CardStacks/CurrentCards").position
					add_child(card)
				Cards.CardType.Multiplier:
					get_node("CardStacks/MultiplierCards").add_child(card)
				Cards.CardType.Bust:
					get_node("CardStacks/BustCards").add_child(card)
			card.boardPosition = Vector2i(i,j)

func onStand(values : Array[int]) -> int: 
	var totalEarnings: int = 0
	var multiplier: int = 1
	var baseEarnings: int = 0
	var row : int = values[1]
	var column : int  = values[0]
	
	var selectedCards : Array = currentCards.filter(func(n:Cards): return n.boardPosition.y == row || n.boardPosition.x == column)
	for card in selectedCards:
		card.FlipCard(1)
		await get_tree().create_timer(0.05).timeout
	await get_tree().create_timer(1.0).timeout
	if selectedCards.any(func(n:Cards): return n.cardType == Cards.CardType.Bust):
		var index: int  = selectedCards.find_custom(func(n): return n.cardType == Cards.CardType.Bust)
		selectedCards[index].animationPlayer.play("Activated")
		await selectedCards[index].animationPlayer.animation_finished
		for card in selectedCards:
			card.FlipCard(-1)
		busted.emit()
		return -1
	var multCards : Array = selectedCards.filter(func(n:Cards): return n.cardType == Cards.CardType.Multiplier)
	var addCards : Array = selectedCards.filter(func(n:Cards): return n.cardType == Cards.CardType.Adder)
	for card in addCards:
		baseEarnings += card.value
		card.animationPlayer.play("Activated")
		var addLabel: Label = get_node("%CurrentRoundContainer/MoneyGained")
		addLabel.text = str(baseEarnings)
		get_node("%HUD").scoreLabelAnimation(to_global(card.position),str(card.value))
		await card.animationPlayer.animation_finished
	for card in multCards:
		multiplier += card.value
		card.animationPlayer.play("Activated")
		var multLabel: Label = get_node("%CurrentRoundContainer/Multiplier")
		multLabel.text = str(multiplier)
		await card.animationPlayer.animation_finished
		#play multCardanimation
	
	totalEarnings += baseEarnings * multiplier
	
	for card in selectedCards:
				card.FlipCard(-1)
		
	return totalEarnings

func onHit():
	var cardTween = create_tween()
	cardTween.set_parallel()
	for i in range(currentCards.size()):
		cardTween.tween_property(currentCards[i],"position",get_node("CardStacks/CurrentCards").position,0.35).set_delay(i * 0.05)
	var adderCards: Array[Cards] = currentCards.filter(func(n:Cards): return n.cardType == Cards.CardType.Adder)
	var bustCard: Cards = CreateCard(Cards.CardType.Bust,-1)
	var multCard: Cards = CreateCard(Cards.CardType.Multiplier,multCardsValues.pop_back())

	await cardTween.finished
	var exhaustCardsTweener = create_tween()
	exhaustCardsTweener.set_parallel()
	var removedCards: Array[Cards]
	for i in range(2):
		var index: int = randi_range(0,adderCards.size() - 1)
		exhaustCardsTweener.tween_property(adderCards[index],"position",get_node("CardStacks/ExhaustCards").position,0.2).set_delay(i * 0.15)
		currentCards.erase(adderCards[index])
		match i:
			0:
				bustCard.boardPosition = adderCards[index].boardPosition
				bustCard.position = get_node("CardStacks/BustCards").position
				currentCards.append(bustCard)
				add_child(bustCard)
			1:
				multCard.boardPosition = adderCards[index].boardPosition
				multCard.position = get_node("CardStacks/MultiplierCards").position
				currentCards.append(multCard)
				add_child(multCard)

		removedCards.append(adderCards.pop_at(index))
	exhaustCardsTweener.set_parallel(false)
	for card in removedCards:
		exhaustCardsTweener.tween_callback(card.queue_free)
	await  exhaustCardsTweener.finished
	var newCardTweener = create_tween()
	newCardTweener.set_parallel()
	newCardTweener.tween_property(multCard,"position",get_node("CardStacks/CurrentCards").position,0.2)
	newCardTweener.tween_property(bustCard,"position",get_node("CardStacks/CurrentCards").position,0.2)

	await newCardTweener.finished
	var cardtweenback = create_tween()
	cardtweenback.set_parallel()
	for i in range(currentCards.size()):
		cardtweenback.tween_property(currentCards[i],"position",currentCards[i].boardPosition * gridSize as Vector2,0.35).set_delay(i * 0.05)
	await  cardtweenback.finished
	
	for i in range(currentCards.size()):
		currentCards[i].FlipCard(1)
	await get_tree().create_timer(0.5).timeout
	for i in range(currentCards.size()):
		currentCards[i].FlipCard(-1)
func onTurnStart():
	generateCardsValue()
	fillCardStacks()
	setUpCurrentCards()
	return
func onTurnEnd():
	for card in lockCards:
		card.FlipCard(-1)
		await get_tree().create_timer(0.05).timeout
	var cardtween: Tween = create_tween()
	cardtween.set_parallel()
	for i in currentCards.size():
		cardtween.tween_property(currentCards[i],"position",get_node("CardStacks/ExhaustCards").position,0.3).set_delay(i * 0.05)
	cardtween.set_parallel()
	for i in lockCards.size():
		cardtween.tween_property(lockCards[i],"position",get_node("CardStacks/ExhaustCards").position,0.3).set_delay(i * 0.05)

	await cardtween.finished
	for card in lockCards:
			card.queue_free()
	lockCards.clear()
	for card in currentCards:
		card.queue_free()
	currentCards.clear()

func firstTimeAxisLocked(card: Cards):
	lockCards.back().position = get_node("CardStacks/CurrentCards").position
	add_child(lockCards.back())
	var tween = create_tween()
	tween.tween_property(card,"position",Vector2(card.boardPosition * gridSize),0.5)
	tween.tween_callback(card.FlipCard.bind(1))
func onAxisLocked(axis: bool, index: int):
	if axis:
		if !lockCards.any(func(n): return n.boardPosition.y == index):
			lockCards.append(CreateCard(Cards.CardType.Locked,1))
			lockCards.back().boardPosition = Vector2(-1,index)
			firstTimeAxisLocked(lockCards.back())
		else:
			AxisLockedHelper(lockCards[lockCards.find_custom(func(n): return n.boardPosition.y == index)])

	else:
		if !lockCards.any(func(n): return n.boardPosition.x):
			lockCards.append(CreateCard(Cards.CardType.Locked,1))
			lockCards.back().boardPosition = Vector2(index,-1)
			firstTimeAxisLocked(lockCards.back())
		else:
			AxisLockedHelper(lockCards[lockCards.find_custom(func(n): return n.boardPosition.x == index)])

func AxisLockedHelper(originalCard: Cards):
	lockCards.append(CreateCard(Cards.CardType.Locked,originalCard.value + 1))
	lockCards.back().boardPosition = originalCard.boardPosition
	lockCards.back().position = get_node("CardStacks/CurrentCards").position
	add_child(lockCards.back())
	var tween = create_tween()
	tween.tween_property(originalCard,"position",get_node("CardStacks/ExhaustCards"),0.5)
	tween.tween_callback(originalCard.queue_free)
	tween.tween_property(lockCards.back(),"position",Vector2(lockCards.back().boardPosition * gridSize),0.5)
