extends Area2D

var plyr: Node = null
var start_pos = Vector2.ZERO
var mid_pos = global_position
var target_pos = Vector2.ZERO

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if body.keys == 0:
			body.keys = 1
			Sounds.play_cling(body.global_position)
			plyr = body

func _physics_process(delta: float) -> void:
	if plyr:
		if start_pos == Vector2.ZERO:
			set_targets()
		global_position = Globals.bezier_curve(start_pos, mid_pos, target_pos, ($Timer.wait_time-$Timer.time_left)/$Timer.wait_time)
		
		if plyr.keys == 0:
			queue_free()

func _on_timer_timeout() -> void:
	if plyr:
		set_targets()

func set_targets():
	if start_pos == Vector2.ZERO:
		target_pos = global_position
	start_pos = target_pos
	mid_pos = (plyr.global_position + global_position) / 2.0 + Vector2(randf_range(-1,1), randf_range(-1,1)) * 600
	target_pos = plyr.global_position
