@tool
class_name SlotMachineSpinBox
extends Range

@export var upTexture: Texture2D:
	get:
		return upTexture
	set(value):
		upTexture = value
		_btn_plus.texture_normal = upTexture
@export var downTexture: Texture2D:
	get:
		return downTexture
	set(value):
		downTexture = value
		_btn_minus.texture_normal = downTexture

@export var panelBackground: Texture2D:
	get:
		return panelBackground
	set(value):
		panelBackground = value
@export var vboxSeperation: int:
	get:
		return vbox.get_theme_constant("separation")
	set(value):
		vboxSeperation = value
		vbox.add_theme_constant_override("separation",value)

var vbox: VBoxContainer
var _btn_minus: TextureButton
var _label: Label
var labelBackground: Panel
var _btn_plus: TextureButton

func _init() -> void:
	# Build the internal UI hierarchy in code
	vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation",-2)
	add_child(vbox)


	_btn_plus = TextureButton.new()
	_btn_plus.texture_normal = upTexture
	_btn_plus.pressed.connect(func(): value += step)
	vbox.add_child(_btn_plus)

	var label_stylebox: StyleBoxTexture = preload("res://label_stylebox.tres")
	_label = Label.new()
	_label.add_theme_color_override("color",Color8(64,51,47,255))
	_label.add_theme_stylebox_override("normal",label_stylebox)
	_label.custom_maximum_size = Vector2(16,16)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_label)

	#labelBackground = Panel.new()
	#vbox.add_child(labelBackground)
	#labelBackground.add_child(_label)

	
	_btn_minus = TextureButton.new()
	_btn_minus.texture_normal = downTexture
	_btn_minus.pressed.connect(func(): value -= step)
	vbox.add_child(_btn_minus)
	# Listen to Range's built-in signal to update the display
	value_changed.connect(_on_value_changed)
	_on_value_changed(value)

func _on_value_changed(new_value: float) -> void:
	if _label:
		_label.text = str(new_value)

func _get_minimum_size() -> Vector2:
	# Ensure the Range control respects the size of its children
	if vbox:
		return vbox.get_combined_minimum_size()
	return Vector2.ZERO
