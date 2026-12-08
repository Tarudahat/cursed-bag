extends StaticBody2D

@onready var explosion = preload("res://entities/explosion_area.tscn")

func explode() -> void:
	var expl_inst = explosion.instantiate()
	expl_inst.global_position = global_position
	expl_inst.dmg = 30
	get_parent().add_child(expl_inst)
	queue_free()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"bloat":
			explode()
