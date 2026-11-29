class_name Board
extends Node2D

#signal moneyGained(value: int)
signal busted

const boardDimenstions: Vector2i = Vector2i(6,4)
const gridSize: Vector2i = Vector2i(32,48)

var flipTime: float

var cardsArray : Array[Cards]
var currentCards: Array[Cards]
var cardScene: PackedScene = preload("res://cards/cards.tscn")


func initBoard():
	flipTime = 1.0
	generateCards()

func generateCards():
	
	for i in range(48):
		var newCard: Cards = cardScene.instantiate();
		match i:
			_ when i < 5:
				newCard.cardType = Cards.CardType.Bust
			_ when i < 35:
				newCard.cardType = Cards.CardType.Adder
				match i:
					_ when i < 15:
						newCard.value = 5
					_ when i < 25:
						newCard.value = 10
					_:
						newCard.value = 20
			_:
				newCard.cardType = Cards.CardType.Multiplier
				match i:
					_ when i < 39:
						newCard.value = 2
					_ when i < 43:
						newCard.value = 3
					_ when i < 47:
						newCard.value = 4
					_:
						newCard.value = 5
		cardsArray.append(newCard)

func setUpCurrentCards():
	var cardtween = create_tween()
	cardtween.set_parallel()
	
	for container in get_node("CardStacks").get_children():
		if container.name == "CurrentCards" || container.name == "ExhaustCards":
			continue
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
	var adderCards : Array[Cards] = cardsArray.filter(func(n:Cards): return n.cardType == Cards.CardType.Adder)
	adderCards.shuffle()
	currentCards.append_array(adderCards.slice(0,21))

	var multCards : Array[Cards] = cardsArray.filter(func(n:Cards): return n.cardType == Cards.CardType.Multiplier)
	multCards.shuffle()
	currentCards.append_array(multCards.slice(0,2))

	var bustCards : Array[Cards] = cardsArray.filter(func(n:Cards): return n.cardType == Cards.CardType.Bust)
	currentCards.append(bustCards[0])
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
		#play bust card animation
		#wait for it to finish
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
		await card.animationPlayer.animation_finished
		#play adderCard animation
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
	var bustCard: Cards = cardsArray[cardsArray.find_custom(func(n:Cards): return n.cardType == Cards.CardType.Bust && !currentCards.has(n))]
	var multCard: Cards = cardsArray[cardsArray.find_custom(func(n:Cards): return n.cardType == Cards.CardType.Multiplier && !currentCards.has(n))]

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
		exhaustCardsTweener.tween_callback(remove_child.bind(card))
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

func onRoundStart():
	fillCardStacks()
	setUpCurrentCards()
	return
func onRoundEnd():
	var cardtween: Tween = create_tween()
	cardtween.set_parallel()
	for i in currentCards.size():
		cardtween.tween_property(currentCards[i],"position",get_node("CardStacks/ExhaustCards").position,0.3).set_delay(i * 0.15)
	await cardtween.finished
	for card in currentCards:
		remove_child(card)
	currentCards.clear()
