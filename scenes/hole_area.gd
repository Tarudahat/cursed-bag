extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body is CharEntity && body.interacts_with_floor:
		body.falling_into_hole = true
		body.play_hardcoded_falling_animation = true
		body.falling_timer.start()
		body.falling_timer.wait_time = 1.0
		body.hole_global_pos = global_position
