class_name Cards
extends Sprite2D

static var atlas: AtlasTexture = AtlasTexture.new()
@onready var animationPlayer : AnimationPlayer = $AnimationPlayer
@onready var flipState: bool = false
var value: int
var cardType: CardType
var boardPosition: Vector2i
enum CardType {Multiplier,Adder,Bust}

func _ready() -> void:
	atlas.atlas = preload("res://cards/Cards.png")
	atlas.region = Rect2(Vector2(0,0),Vector2(32,48))
	texture = atlas
	var animation = animationPlayer.get_animation("Flip").duplicate()
	var trackIndex: int = animationPlayer.get_animation("Flip").find_track(".:texture",Animation.TrackType.TYPE_VALUE)
	animation.track_set_key_value(trackIndex,1,atlas)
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
	
