extends Node2D

@export var countable_id = 0

func _ready() -> void:
	rotate(randf_range(-2*PI,2*PI))
	if get_child(countable_id):
		get_child(countable_id).visible = true
