extends Node3D

signal harvested(amount: int)

@export var max_capacity : float = 100
@export var generation_per_second : float:
	set = set_generation_per_second
@export var fill_material: Material:
	set = set_tube_fill_material
@export var current_capacity : float = 0
@export var increment_per_cycle : float = 10


@onready var tube_fill : MeshInstance3D = $Fill
@onready var lever : MeshInstance3D = $LeverStick
@onready var generation_timer : Timer = $GenerationTimer
@onready var animation_player : AnimationPlayer = $AnimationPlayer

var _generation_per_second : float = 1.0
var _tube_fill_material : Material = null
var _is_pulling_lever : bool = false


func _ready() -> void:
	tube_fill.scale = Vector3(1, 0, 1)
	_apply_generation_rate()
	_apply_tube_fill_material()


# Llamado por el Raycast/Jugador
func interact(_player):
	if current_capacity > 0.0:
		_collect()
	
	# Se puede tirar la palanca aunque esté vacío
	if !_is_pulling_lever:
		_pull_lever()


# Llamado al interactuar con el medidor
func _pull_lever():
	_is_pulling_lever = true
	animation_player.play("pull_lever")
	
	await animation_player.animation_finished
	_is_pulling_lever = false


func _collect():
	harvested.emit(current_capacity)
	current_capacity = 0.0
	_update_fill_model()


func _on_generation_timer_timeout():
	var new_value = current_capacity + increment_per_cycle
	current_capacity = clamp(new_value, 0, max_capacity)
	_update_fill_model()


func _update_fill_model():
	var scale = 0.0
	if current_capacity != 0:
		scale = 1 / (max_capacity / current_capacity)
	
	tube_fill.scale.y = scale


# ===== GENERATION_PER_SECOND ===== #


func set_generation_per_second(v: float):
	_generation_per_second = max(0, v)
	_apply_generation_rate()


func _apply_generation_rate():
	if generation_timer == null: return
	
	if _generation_per_second <= 0.0:
		generation_timer.stop()
	else:
		generation_timer.wait_time = 1.0 / max(0.1, _generation_per_second)
		if generation_timer.is_stopped():
			generation_timer.start()


# ===== TUBE_FILL_MATERIAL ===== #


func set_tube_fill_material(v: Material):
	_tube_fill_material = v
	_apply_tube_fill_material()


func _apply_tube_fill_material():
	if tube_fill == null: return
	tube_fill.set_surface_override_material(0, _tube_fill_material)
