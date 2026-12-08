extends CharEntity
class_name Player

var player_spear_texture = preload("res://assets/player/spear.png")
var bullet_rsrc = preload("res://entities/enemies/bullet.tscn")
var rocket_rsrc = preload("res://entities/enemies/rocket.tscn")
var current_sprite: AnimatedSprite2D

const SPEED = 700.0
const JUMP_VELOCITY = -400.0

const CAM_SPEED = 900
var cam_speed_multiply = 1.0
const CAM_SCRN_CHANGE_SPEED = 800 * 5.2
const MAX_CAM_DIST = 300.0

var target_look_coord: Vector2

var screen_change_cam_target: Vector2
var should_change_screen_target: bool = true
var screen_change_cam_target_set: bool = false
var moved_room: bool = true

var cam_target_distance = 0
var cam_target_direction: Vector2
var group_cam_limits: PackedVector2Array

var room_respawn_point: Vector2
var inventory = [-1,-1,-1]
var inventory_size: int = 1

var current_sword_look = Vector2.ZERO
var current_sword_speed = 20
var mouse_speed = 0

var can_jump = true
var air_t = 0
var in_air = false

const atk_max = 25

var atk = atk_max;

var is_inv = false
var gems = 0
var keys = 0

var curse_cap = 350
var hp_min= 25
var atk_min = 5

var attacking = false
var attacking_cooldown = false
var atk_angl = 0.0
var atk_angl_init = 0.0

@export var active_weapon: Gacha.GachaWeapons

var perma_shield = false

var can_fire = true
var fire_cooldown = false
var blast_node = preload("res://entities/player/sword_blast.tscn")
var player_ui_rsrc = preload("res://entities/player/player_ui.tscn")
var cam_is_moving: bool = false
var item_slots

func _ready() -> void:
	active_weapon = Persistant.persistant_data["active_weapon"] as Gacha.GachaWeapons
	
	$Spear/CollisionShape2D.disabled = true
	$Spear/Sprite2D.texture = player_spear_texture
	
	if active_weapon != Gacha.GachaWeapons.SwordAndShield:
		$Sword.hide()
		$Sword/CollisionShape2D.disabled = true
		
		$Shield.hide()
		$Shield/CollisionShape2D.disabled = true
	
	match active_weapon:
		Gacha.GachaWeapons.GachaSpear:
			$Spear/CollisionShape2D.disabled = false
			$Spear.visible = true
			$Spear.spear_owner = self
			$Spear.throw_height = 200
			$Spear/AnimationPlayer.speed_scale = 1.5
		Gacha.GachaWeapons.Gun:
			$Gun.visible = true
	
	match Persistant.persistant_data["active_skin"] as Gacha.GachaSkins:
		Gacha.GachaSkins.Hero:
			current_sprite = $sprite/hero
		Gacha.GachaSkins.Girl:
			current_sprite = $sprite/girl
		Gacha.GachaSkins.Anime:
			current_sprite = $sprite/anime
		_:
			current_sprite = $sprite/hero
			
	current_sprite.visible = true
	
	super()
	Globals.player_node = self
	
	if Persistant.is_gacha_item_equipped(Gacha.GachaItems.HPBonus):
		max_hp += 100
	if Globals.player_gems != -1:
		gems = Globals.player_gems
		
		hp = Globals.player_current_hp
		perma_shield = Globals.perm_shield
		curse_cap = Globals.curse_cap
		inventory = Globals.inventory
	else:
		hp = max_hp
		atk = atk_max
		gems = 0
		if Persistant.is_gacha_item_equipped(Gacha.GachaItems.EasyMode):
			curse_cap *= 2
		Globals.curse_cap = curse_cap
	
	if Globals.player_ui == null:
		var player_ui = player_ui_rsrc.instantiate()
		get_parent().get_parent().add_child.call_deferred(player_ui)
		Globals.player_ui = player_ui.get_node("PlayerUI")
	
	if Persistant.is_gacha_item_equipped(Gacha.GachaItems.Inventory_I):
		inventory_size += 1
	if Persistant.is_gacha_item_equipped(Gacha.GachaItems.Inventory_II):
		inventory_size += 1
	
	item_slots = Globals.player_ui.get_node("ItemSlots")
	for item_slot_idx in range(0,inventory_size):
		item_slots.get_children()[item_slot_idx].visible = true
	
	current_sprite.material.set_shader_parameter("enabled", false)
	$Camera2D.top_level = true
	$Camera2D.global_position = global_position
	room_respawn_point = global_position

	if Persistant.is_gacha_item_equipped(Gacha.GachaItems.RunningShoes):
		speed_multiply = 1.3


func _process(delta: float) -> void:
	# camera limits
	if !group_cam_limits.is_empty():
		$Camera2D.limit_top = group_cam_limits[0].y
		$Camera2D.limit_left = group_cam_limits[0].x
		$Camera2D.limit_bottom = group_cam_limits[1].y
		$Camera2D.limit_right = group_cam_limits[1].x

	# stat max calc based on curse cap
	var inv_curse_percentage: float = 1.0 - (min(gems, curse_cap) as float / curse_cap as float)
	
	var curse_hp = hp_min + inv_curse_percentage * (max_hp - hp_min)
	if hp > curse_hp: # cap
		hp = round(curse_hp)

	var bullet_atk = 0
	var curse_atk = atk_min + inv_curse_percentage * (atk_max - atk_min)
	if atk > curse_atk: # cap
		atk = round(curse_atk)
		
	if has_node("Spear"):
		$Spear.dmg  = round(atk_min + inv_curse_percentage * (15 - atk_min))
		
	bullet_atk = round(atk_min + inv_curse_percentage * (10 - atk_min))
		
	if gems >= curse_cap:
		apply_status_effect(StatusEffect.INSTANT_DEATH, 0.1)
		
	if Globals.player_gems != gems:
		Globals.player_gems = gems
	Globals.player_current_hp = hp
	

	# curse level effects
	can_jump = (gems < curse_cap * 0.70)
	can_fire = !(gems >= curse_cap * 0.25)
		
	match active_weapon:
		Gacha.GachaWeapons.SwordAndShield:
			
			if (gems >= curse_cap * 0.40) && not perma_shield:
				$Shield.set_collision_layer_value(4, false)
				$Shield.visible = false
			else:
				$Shield.set_collision_layer_value(4, true)
				$Shield.visible = true
			
			if $Shield.visible == false && perma_shield:
				$Shield.set_collision_layer_value(4, true)
				$Shield.visible = true
		

			# attack blast
			if Input.is_action_pressed("fire_btn"):
				if can_fire && !fire_cooldown:
					Sounds.bullet.play()
					Sounds.bullet.position = global_position
					var blast = blast_node.instantiate()
					blast.direction = current_sword_look.normalized()
					blast.rotation = $Sword.rotation
					blast.position = $Sword.global_position + blast.direction * 200
					get_parent().add_child(blast)
					fire_cooldown = true
					$blast_timer.start()
					
			# attack sword
			if Input.is_action_pressed("hit_btn") && !attacking && !attacking_cooldown:
				attacking = true
				attacking_cooldown = true
				atk_angl_init = (get_local_mouse_position() - $Sword.position).angle()
				atk_angl = atk_angl_init - PI / 2.5
				Sounds.play_swing(global_position)
				
		Gacha.GachaWeapons.GachaSpear:
			if has_node("Spear"):
				$Spear/CollisionShape2D.disabled = !$Spear.being_jabbed && !$Spear/AnimationPlayer.is_playing()
				
				# attack spear jab
				if Input.is_action_pressed("hit_btn") && !$Spear.being_thrown && !$Spear.being_jabbed:
					$Spear.init_jab(to_global(get_local_mouse_position()))
				
				# attack throw spear
				if Input.is_action_pressed("fire_btn"):
					if (gems < curse_cap * 0.40) && !fire_cooldown && !$Spear.being_thrown && !$Spear.being_jabbed:
						$Spear.init_throw(to_global(get_local_mouse_position()))
						fire_cooldown = true
						$blast_timer.start(1.0)
		Gacha.GachaWeapons.Gun:
			# attack shoot
			if Input.is_action_pressed("hit_btn") && !attacking_cooldown:
				var bullet = bullet_rsrc.instantiate()
				bullet.player_owned = true
				bullet.dmg = bullet_atk
				bullet.speed *= 2
				bullet.direction = current_sprite.position.direction_to(target_look_coord)
				bullet.global_position = current_sprite.global_position + 300 * bullet.direction
				
				get_parent().add_child(bullet)
				$atk_timer.start(0.18)
				attacking_cooldown = true
	
			# launch rocket
			if Input.is_action_pressed("fire_btn"):
				if (gems < curse_cap * 0.40) && !fire_cooldown:
					var bullet = rocket_rsrc.instantiate()
					bullet.player_owned = true
					bullet.speed *= 2
					bullet.target_position = to_global(get_local_mouse_position())
					bullet.global_position = current_sprite.global_position + 300 * current_sprite.position.direction_to(target_look_coord)
					
					get_parent().add_child(bullet)
					
					fire_cooldown = true
					$blast_timer.start(1.0)
					
	# jump
	if Input.is_action_just_pressed("ui_accept") && !in_air && can_jump:
		in_air = true
		
		
func _physics_process(delta: float) -> void:
	# use items
	if Input.is_action_just_pressed("item_1"):
		use_item(0)
	if Input.is_action_just_pressed("item_2"):
		use_item(1)
	if Input.is_action_just_pressed("item_3"):
		use_item(2)
	
	# movement and cam
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction == Vector2.UP:
		current_sprite.play("back")
	elif direction == Vector2.DOWN:
		current_sprite.play("front")
	elif direction != Vector2.ZERO:
		current_sprite.play("side")
		current_sprite.flip_h = direction.x > 0

	if direction || has_status_effect(CharEntity.StatusEffect.BOUNCY):
		
			
		velocity = direction * SPEED * speed_multiply
		cam_target_distance = move_toward(cam_target_distance, MAX_CAM_DIST, CAM_SPEED * abs(speed_multiply) * delta * cam_speed_multiply)
		cam_target_distance = clamp(cam_target_distance, -MAX_CAM_DIST, MAX_CAM_DIST)
		cam_target_direction = (direction * speed_multiply).normalized()
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * abs(speed_multiply))
		velocity.y = move_toward(velocity.y, 0, SPEED * abs(speed_multiply))
	
	if should_change_screen_target:
		velocity = Vector2.ZERO
		cam_target_distance = 0

		if screen_change_cam_target_set:
			$Camera2D.limit_enabled = !should_change_screen_target
			$Camera2D.global_position.x = move_toward($Camera2D.global_position.x, screen_change_cam_target.x, CAM_SCRN_CHANGE_SPEED * delta * cam_speed_multiply)
			$Camera2D.global_position.y = move_toward($Camera2D.global_position.y, screen_change_cam_target.y, CAM_SCRN_CHANGE_SPEED * delta * 10 / 16 * cam_speed_multiply)
			
			if screen_change_cam_target.is_equal_approx($Camera2D.global_position):
				cam_speed_multiply = 1.0
				should_change_screen_target = false
				screen_change_cam_target_set = false
				$Camera2D.limit_enabled = true
	else:
		if has_status_effect(CharEntity.StatusEffect.BOUNCY):
			cam_speed_multiply = 2.5
			
		var cam_target = global_position + cam_target_direction * cam_target_distance
		$Camera2D.global_position.x = move_toward($Camera2D.global_position.x, cam_target.x, CAM_SPEED * abs(speed_multiply) * delta * cam_speed_multiply)
		$Camera2D.global_position.y = move_toward($Camera2D.global_position.y, cam_target.y, CAM_SPEED * abs(speed_multiply) * delta * cam_speed_multiply)
		
	if Persistant.settings["weapon_target_method"] == 0:
		target_look_coord = get_local_mouse_position() # around player
	else:
		target_look_coord = get_global_mouse_position() - $Camera2D.get_screen_center_position() # around screen center
	
	match active_weapon:
		Gacha.GachaWeapons.SwordAndShield:
			# sword anime
			if !attacking:
				mouse_speed = max(mouse_speed, Input.get_last_mouse_velocity().length())
				
				current_sword_speed = move_toward(current_sword_speed, mouse_speed, 5)
				
				current_sword_look.x = move_toward(current_sword_look.x, target_look_coord.x, current_sword_speed)
				current_sword_look.y = move_toward(current_sword_look.y, target_look_coord.y, current_sword_speed)
			else:
				if has_status_effect(StatusEffect.TINY):
					atk_angl += 0.15 * 1.5
				else:
					atk_angl += 0.15 * abs(speed_multiply)
				current_sword_look = Vector2(cos(atk_angl), sin(atk_angl))
				if atk_angl > atk_angl_init + PI / 2.5:
					$atk_timer.start()
					attacking = false
		Gacha.GachaWeapons.GachaSpear:
			
			if has_node("Spear"):
				$Spear.rotation = $sprite.get_angle_to(to_global(target_look_coord))
				$Spear.position = $sprite.position + target_look_coord.normalized() * 120
				
		Gacha.GachaWeapons.Gun:
			$Gun.rotation = $sprite.get_angle_to(to_global(target_look_coord))
			$Gun.position = $sprite.position + target_look_coord.normalized() * 120
	
	set_collision_mask_value(2, !has_status_effect(CharEntity.StatusEffect.HOVER))
	
	# 1 wall, 2 hole, 3 enemy, 4 bullet, 5 player detection
	# jump anim
	if in_air:
		set_collision_mask_value(2, false) # let pass through jumpable
		set_collision_layer_value(2, false)
		set_collision_mask_value(8, false)
		set_collision_layer_value(4, false) # let pass through, bullets
		if air_t < PI / 2:
			air_t += 4 * delta
		else:
			air_t += 3.6 * delta
			
		$sprite.position.y = sin(air_t) * -150
		status_indicator.position.y =  sin(air_t) * -150
		$Sword.position.y = sin(air_t) * -150
		$Shield.position.y = sin(air_t) * -150
		if sin(air_t) < 0:
			status_indicator.position.y = 0
			$sprite.position.y = 0
			$Sword.position.y = 0
			$Shield.position.y = 0
			in_air = false
			set_collision_mask_value(2, true)
			set_collision_layer_value(2, true)
			set_collision_mask_value(8, true)
			set_collision_layer_value(4, true) # let pass through, enemies
			
			air_t = 0

	#sword layering	& direction
	match active_weapon:
		Gacha.GachaWeapons.GachaSpear:
			if has_node("Spear"):
				if fposmod($Spear.rotation, PI * 2) < PI * 4 / 5:
					$Spear.z_index = 2
				else:
					$Spear.z_index = 0
		Gacha.GachaWeapons.SwordAndShield:
			if fposmod($Sword.rotation, PI * 2) < PI * 4 / 5:
				$Sword.z_index = 2
			else:
				$Sword.z_index = 0
		Gacha.GachaWeapons.Gun:
			if fposmod($Gun.rotation, PI * 2) < PI * 4 / 5:
				$Gun.z_index = 2
			else:
				$Gun.z_index = 0


	$Sword.look_at(to_global(current_sword_look + $Sword.position))
	$Shield.look_at(to_global(target_look_coord))
	
	char_entity_move_and_slide()
	
func _on_blast_timer_timeout() -> void:
	fire_cooldown = false

func _on_atk_timer_timeout() -> void:
	attacking_cooldown = false

func _on_sword_body_entered(body: Node2D) -> void:
	if attacking:
		if body is CharEntity && !(body is Player):
			body.knockback(global_position.direction_to(body.global_position) * knockback_strength)
			if is_bouncer:
				body.apply_status_effect(CharEntity.StatusEffect.BOUNCY)
			if has_status_effect(CharEntity.StatusEffect.DEATH_BRINGER):
				body.damage(999999999999)
			body.damage(atk)

func has_item(item: DungeonItems.Items) -> bool:
	return item in inventory

func use_item(index: int):
	var item: DungeonItems.Items = inventory[index] as DungeonItems.Items
	DungeonItems.use_item(item, self)
			
	if Globals.player_ui && item != -1:
		item_slots = Globals.player_ui.get_node("ItemSlots")
		item_slots.get_children()[index].texture_normal = DungeonItems.empty_item_slot_texture
		
	inventory[index] = -1

func add_item(item: DungeonItems.Items):
	var open_index = inventory.find(-1)
	if open_index != -1:
		inventory[open_index] = item
		if Globals.player_ui:
			item_slots = Globals.player_ui.get_node("ItemSlots")
			item_slots.get_children()[open_index].texture_normal = DungeonItems.get_item_texture(item, true)
	Globals.inventory = inventory
	
func is_inventory_full() -> bool:
	return 3 - inventory.count(-1) >= inventory_size

func _on_got_hit(hp: Variant) -> void:
	set_collision_layer_value(3, false) # let pass through enemies
	set_collision_mask_value(3, false) # let pass through enemies
	current_sprite.material.set_shader_parameter("enabled", true)
	Sounds.play_oof(global_position)
	

func _on_inv_end() -> void:
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)
	current_sprite.material.set_shader_parameter("enabled", false)
	dmg_timer.wait_time = 1.0


func _on_died() -> void:
	if Persistant.is_gacha_item_equipped(Gacha.GachaItems.ExtraLife) && !Globals.extra_life_used:
		var inv_curse_percentage: float = 1.0 - (min(gems, curse_cap) as float / curse_cap as float)
		hp = round(hp_min + inv_curse_percentage * (max_hp - hp_min))
		dmg_timer.start(7.0)
		Sounds.play_yippie(global_position)
		Globals.extra_life_used = true
	else:
		Globals.player_gems = 0
		Globals.player_current_hp = max_hp
		Globals.game_over()



func _on_fell_into_hole() -> void:
	damage(5)
	rotation = 0
	scale = default_scale
	
	if has_status_effect(StatusEffect.TINY):
		scale = default_scale * 0.40
		
	global_position = room_respawn_point
	falling_into_hole = false
	
	$Camera2D.global_position = $Camera2D.get_screen_center_position()
	cam_speed_multiply = 1.6
	should_change_screen_target = true
	screen_change_cam_target_set = true


func _on_status_effect_cleared(status_effect: Variant) -> void:
	if status_effect == StatusEffect.SLOW ||  status_effect == StatusEffect.STUN:
		if Persistant.is_gacha_item_equipped(Gacha.GachaItems.RunningShoes):
			speed_multiply = 1.3


func _on_got_healed(hp: Variant) -> void:
	var inv_curse_percentage: float = 1.0 - (min(gems, curse_cap) as float / curse_cap as float)
	var curse_hp = hp_min + inv_curse_percentage * (max_hp - hp_min)
	if hp > curse_hp: # cap
		hp = round(curse_hp)


func _on_timer_timeout() -> void:
	$shadow.flip_h = !$shadow.flip_h
	$shadow.flip_v = !$shadow.flip_v
