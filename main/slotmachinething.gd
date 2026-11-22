extends Control

@export var board: Board

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if board != null:
		#get_node("StandLever").connect("pressed",onStand)
		get_node("HitButton").connect("pressed",onHit)

func onHit():
	board.onHit()
#func onStand():
