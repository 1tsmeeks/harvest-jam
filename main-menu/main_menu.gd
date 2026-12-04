extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SceneManager.currentScene = self
	get_node("ButtonContainer/PlayButton").connect("pressed",func(): SceneManager.changeScene("res://main/main.tscn"))
	get_node("ButtonContainer/QuitButton").connect("pressed",get_tree().quit)
	pass # Replace with function body.
