class_name Cards
extends Sprite2D

@onready var atlas: AtlasTexture = AtlasTexture.new()
@onready var animationPlayer : AnimationPlayer = $AnimationPlayer
@onready var flipState: bool = false
var value: int
var cardType: CardType
var boardPosition: Vector2i
enum CardType {Adder,Multiplier,Bust,Locked}

func _ready() -> void:
	atlas.atlas = preload("res://cards/Cards.png")
	atlas.region = Rect2(Vector2(0,0),Vector2(32,48))
	texture = atlas.duplicate_deep()

	atlas.region = Rect2(Vector2((cardType + 1) * 32,0),Vector2(32,48))

	var animation = animationPlayer.get_animation("Flip").duplicate()
	var trackIndex: int = animationPlayer.get_animation("Flip").find_track(".:texture",Animation.TrackType.TYPE_VALUE)
	animation.track_set_key_value(trackIndex,1,atlas.duplicate_deep())

	var lib: AnimationLibrary = animationPlayer.get_animation_library("").duplicate()
	lib.remove_animation("Flip")
	lib.add_animation("Flip", animation)
	
	animationPlayer.remove_animation_library("")
	animationPlayer.add_animation_library("", lib)
	for label in get_node("Value").get_children():
		if cardType != CardType.Bust:
			label.text = str(value)
		else:
			label.text = "!"
	get_node("Value").hide()
	
func FlipCard(flipType: int):
	match flipType:
		0:
			if !flipState:
				animationPlayer.play("Flip")
			pass
		1:
			if !flipState:
				animationPlayer.play("Flip")	
				animationPlayer.play_section("Flip",0,0.3)
				flipState = true
				pass
		-1:
			if flipState:
				animationPlayer.play_section("Flip",0.3,0.6)
				flipState = false
	
