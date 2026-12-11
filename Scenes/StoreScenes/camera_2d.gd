extends Camera2D

var _dragging := false
var _last_mouse_pos := Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
		_dragging = event.is_pressed()
		if _dragging:
			_last_mouse_pos = event.position
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging:
		# Multiply by zoom so dragging feels consistent at any zoom level
		position += (_last_mouse_pos - event.position) / zoom
		_last_mouse_pos = event.position
		get_viewport().set_input_as_handled()
