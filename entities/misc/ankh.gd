extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.curse_cap += 300
		Globals.curse_cap = body.curse_cap
		call_deferred("queue_free")
		Sounds.play_yippie(global_position)
