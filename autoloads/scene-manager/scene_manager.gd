extends Node

var currentScene: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func changeScene(newScenePath: String):
	print("changing scene")
	var newScene: PackedScene = ResourceLoader.load(newScenePath) as PackedScene
	var newSceneNode: Node = newScene.instantiate()
	add_child(newSceneNode)
	currentScene.queue_free()
	currentScene = newSceneNode
