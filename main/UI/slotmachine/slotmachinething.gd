extends Control
@export var num_options: int = 6;
@export var slots : Array[ColorRect]

signal rowOrColumnLocked(rowOrColumn: bool, index: int )
# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("Buttons/VLockButton").connect("pressed",func(): onButtonPressed(false))
	get_node("Buttons/HLockButton").connect("pressed",func(): onButtonPressed(true))

func onStand(values : Array[int]):
	var offsets = {}
	var spin_step: float = 1.0 / float(num_options)
	
	for i in slots.size():
		offsets[slots[i]] = {"from": slots[i].material.get_shader_parameter("y_offset"), "to": 3.0 + values[i] * spin_step}
	var tween = create_tween()
	tween.tween_method(func(v):
		for slot in slots:
			slot.material.set_shader_parameter("y_offset",lerp(offsets[slot].from, offsets[slot].to,v)),
		0.0,1.0,1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(func ():
		for i in slots.size():
			slots[i].material.set_shader_parameter("y_offset",values[i] * spin_step),
		)
	await tween.finished
func setRolls(rolls: int):
	get_node("Rolls").text = str(rolls)
		
func onButtonPressed(rowOrColumn: bool):
	var value: int
	if rowOrColumn:
		value = get_node("WallLockContainer/HMySpinBox").value
	else:
		value = get_node("WallLockContainer/VMySpinBox").value
	rowOrColumnLocked.emit(rowOrColumn,value - 1)
