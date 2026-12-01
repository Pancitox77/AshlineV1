extends StaticBody3D

## Señal emitida cuando el jugador interactúa con la escalera.
## Se espera que la UI muestre un fade a negro para disimular el cambio de posición.
signal teleported


@export var ceil_spawn : Marker3D
@export var floor_spawn : Marker3D


# Devuelve "subir" o "bajar", dependiendo de si está arriba o abajo
func get_prompt(player) -> String:
	return tr("prompt.go_down") \
		if _is_above(player.global_position) \
		else tr("prompt.go_up")


# Interacción con el Raycast
func interact(player):
	# Teletransportar al otro extremo
	var destiny : Marker3D = _get_destiny(player.global_position)
	player.global_position = destiny.global_position
	
	# Reiniciar jugador
	player.rotation.y = destiny.rotation.y
	player.velocity = Vector3.ZERO
	
	teleported.emit()


func _is_above(player_pos: Vector3) -> bool:
	var ceil_pos : float = ceil_spawn.global_position.y
	var floor_pos : float = floor_spawn.global_position.y
	return player_pos.y > (ceil_pos + floor_pos) / 2.0


func _get_destiny(player_pos: Vector3) -> Marker3D:
	return floor_spawn if _is_above(player_pos) else ceil_spawn
