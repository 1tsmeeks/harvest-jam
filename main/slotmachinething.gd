extends Control
@export var num_options: int = 5;
@export var slots : Array[ColorRect]


func onStand(values : Array[int]):
	var offsets = {}
	var spin_step: float = 1.0 / float(num_options)
	
	for slot in slots:
		values.append(randi_range(0,num_options - 1))
		offsets[slot] = {"from": slot.material.get_shader_parameter("y_offset"), "to": 3.0 + values[-1] * spin_step}
	var tween = create_tween()
	tween.tween_method(func(v):
		for slot in slots:
			slot.material.set_shader_parameter("y_offset",lerp(offsets[slot].from, offsets[slot].to,v)),
		0.0,1.0,1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(func ():
		for i in slots.size():
			print(values[-1])
			slots[i].material.set_shader_parameter("y_offset",values[i] * spin_step),
		)
func setRolls(rolls: int):
	get_node("Label").text = str(rolls)
		
