extends CharEnemy

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var plyr = null

var init_shots_done = false
var init_pos = Vector2.INF
var reloading = false
var shot_max = 10
var can_shoot = true
var shots = 0

var bullet_node = preload("res://entities/enemies/bullet.tscn")

func _ready() -> void:
	super()
	$Sprite2D.material.set_shader_parameter("enabled", false)


func _physics_process(delta: float) -> void:
	if agro:
		if init_shots_done:
			var mov_dir = global_position.direction_to(plyr.global_position)
			if shots <= shot_max && can_shoot:
				var blast = bullet_node.instantiate()
				blast.speed = 300
				blast.direction = mov_dir
				blast.global_position = global_position + blast.direction * 10
				get_parent().add_child(blast)
				can_shoot = false
				shots += 1
				$shotcooldown.start()
		elif !$AnimationPlayer.is_playing():
			$AnimationPlayer.play("shoot")
			
	if shots > shot_max && !reloading:
		$AnimationPlayer.play("poof0")
			
	velocity = Vector2.ZERO
	char_entity_move_and_slide()
	
	for i in get_slide_collision_count():
		var collider = get_slide_collision(i).get_collider()
		if collider is Player:
			collider.damage(5)


func _on_got_hit(hp) -> void:
	$Sprite2D.material.set_shader_parameter("enabled", true)

func _on_inv_end() -> void:
	$Sprite2D.material.set_shader_parameter("enabled", false)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		agro = true
		plyr = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Player:
		agro = false


func _on_shotcooldown_timeout() -> void:
	can_shoot = true

func _on_tp_cooldown_timeout() -> void:
	$AnimationPlayer.play("shoot")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"poof0":
			$AnimationPlayer.call_deferred("play","RESET")
			$tp_cooldown.start()
			reloading = true
			var next_pos = init_pos + Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * 500
			var find_nice_place_count = 0
			while Globals.player_node && global_position.distance_to(Globals.player_node.global_position) > 200 && Globals.level_node && Globals.level_node.is_in_wall(next_pos) && find_nice_place_count < 10:
				find_nice_place_count += 1
				next_pos = init_pos + Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * 500
				
			global_position = next_pos
			Sounds.ooo3.position = global_position
			Sounds.ooo3.play()
		"shoot":
			init_shots_done = true
			shots = 0
			reloading = false
