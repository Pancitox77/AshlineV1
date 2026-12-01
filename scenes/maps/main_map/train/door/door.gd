extends StaticBody3D

const DOOR_WIDTH := 1.2

@export var displacement := Vector3(-1.2, 0, 0)
@export var animation_duration := 0.5 # segundos

var _open_position: Vector3
var _closed_position: Vector3

var is_open : bool = false
var _tween : Tween


func _ready() -> void:
	_open_position = position
	_closed_position = position + displacement


func get_prompt(_player):
	return tr("prompt.close") if is_open else tr("prompt.open")


func interact(_player):
	toggle_open()


func toggle_open():
	if _tween and _tween.is_valid():
		_tween.kill()
	
	# Calcular posiciones
	var current_pos = position
	var destiny = _closed_position if is_open else _open_position
	var remaining_distance: float = current_pos.distance_to(destiny)
	var total_distance: float = _closed_position.distance_to(_open_position)
	
	# Calcular duración
	if total_distance <= 0.0:
		is_open = not is_open
		return
	
	var duration = animation_duration * (remaining_distance / total_distance)
	
	# Animar
	_tween = create_tween().set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "position", destiny, duration)
	
	is_open = not is_open
