extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_node("VBoxContainer/ButtonContainer/PlayButton").connect("pressed",func(): SceneManager.changeScene("res://main/main.tscn"))
	get_node("VBoxContainer/ButtonContainer/QuitButton").connect("pressed",get_tree().quit)
	pass # Replace with function body.
