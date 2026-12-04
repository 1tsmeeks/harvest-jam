extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("NinePatchRect/VBoxContainer/Home").pressed.connect(func(): SceneManager.changeScene("res://main-menu/main_menu.tscn"))
	get_node("NinePatchRect/VBoxContainer/Restart").pressed.connect(func(): SceneManager.changeScene("res://main/main.tscn"))
