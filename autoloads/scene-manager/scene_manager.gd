extends Node

var currentScene: Node

func changeScene(newScenePath: String):
	print("changing scene")
	var newScene: PackedScene = ResourceLoader.load(newScenePath) as PackedScene
	var newSceneNode: Node = newScene.instantiate()
	
	currentScene.queue_free()
	get_tree().root.add_child(newSceneNode)
	currentScene = newSceneNode
