extends CanvasLayer


func scoreLabelAnimation(position: Vector2, text: String):
	#position = get_child(0).to_local(position)
	var label = Label.new()
	label.text = text
	label.position = position
	get_child(0).add_child(label)
	var tween: Tween = create_tween()
	tween.set_parallel()
	tween.tween_property(label,"position",label.position + Vector2(0,-20), 1)
	tween.tween_property(label,"modulate",Color8(255,255,255,0),1)
	tween.set_parallel(false)
	tween.tween_callback(label.queue_free)
