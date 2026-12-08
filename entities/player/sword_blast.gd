extends Area2D

var direction = Vector2.ZERO

func _ready() -> void:
	if Persistant.persistant_data:
		var feature_active: bool = Persistant.is_gacha_item_equipped(Gacha.GachaItems.Feature)
		set_collision_mask_value(1, !feature_active)
		set_collision_layer_value(1, !feature_active)
	
	Sounds.play_fwoot(global_position)

func _process(delta: float) -> void:
	position += direction * 1500 * delta


func _on_body_entered(body: Node2D) -> void:
	if body is CharEntity && !(body is Player):
		body.damage(25)
	elif body is TileMapLayer:
		call_deferred("queue_free")

func _on_timer_timeout() -> void:
	self.queue_free()
