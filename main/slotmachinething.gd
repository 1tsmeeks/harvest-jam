extends Control
@export var num_options: int = 5;
@export var slots : Array[ColorRect]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_parent() != null:
		get_node("StandLever").connect("pressed",Main.eventBus.onStand.emit)
		get_node("HitButton").connect("pressed",Main.eventBus.onHit.emit)
		Main.eventBus.onStand.connect(onStand)

func onStand():
	var values = []
	var offsets = {}
	var spin_step: float = 1.0 / float(num_options)
	
	for slot in slots:
		values.append(randi_range(0,num_options))
		offsets[slot] = {"from": slot.material.get_shader_parameter("y_offset"), "to": 3.0 + values[-1] * spin_step}
	var tween = create_tween()
	tween.tween_method(func(v):
		for slot in slots:
			slot.material.set_shader_parameter("y_offset",lerp(offsets[slot].from, offsets[slot].to,v)),
		0.0,1.0,1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(func ():
		for slot in slots:
			slot.material.set_shader_parameter("y_offset",values[-1] * spin_step),
		)

		
