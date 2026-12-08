extends Area2D
class_name Bullet

var player_owned: bool = false

var direction = Vector2.ZERO
var knockback_strength = 3000
@export var speed = 500
@export var dmg = 3

func _ready() -> void:
	look_at(to_global(direction))
	if player_owned:
		$Sprite2D.play("player")
		set_collision_mask_value(7, true)
	else:
		$Sprite2D.play("default")
	Sounds.play_fwoot(global_position)

func _process(delta: float) -> void:
	position += direction * speed * delta


func _on_timer_timeout() -> void:
	self.queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.get_parent() is Player && !body.get_parent().in_air && body.get_name() == "Shield":
		Sounds.block.global_position = global_position
		Sounds.block.play()
		self.queue_free()
	if body.get_parent() is Level && not body is CharEnemy:
		self.queue_free()
	if body is Player && !body.in_air || player_owned && body is CharEntity:
		body.knockback(global_position.direction_to(body.global_position) * knockback_strength)
		body.damage(dmg)
		Sounds.block2.global_position = global_position
		Sounds.block2.play()
		self.queue_free()
		
