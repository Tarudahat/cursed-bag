extends Node

var balls_rsrc = preload("res://scenes/gacha_ball.tscn")
var gacha_balls: Array[Node2D] = []

var rolling: bool = false

func _ready() -> void:
	var gotten_gacha_count: int = Persistant.persistant_data["gacha_items"].size()\
		+ Persistant.persistant_data["gacha_skins"].size()\
		+ Persistant.persistant_data["gacha_weapons"].size()
		
	for i in Gacha.gacha_max - gotten_gacha_count:
		var ball_inst = balls_rsrc.instantiate()
		gacha_balls.append(ball_inst)
		ball_inst.global_position = $GachaBalls.global_position + 50*Vector2(cos(i/10), sin(i/10))
		add_child(ball_inst)
	
	if Persistant.persistant_data:
		$curr_gems.text = str(Persistant.persistant_data["gem_count"])
		
	$SoldOut.visible = Gacha.all_collected()
	

# --- anim slop ---

func mix():
	for ball in gacha_balls:
		if ball && ball.global_position.y > $Camera2D.global_position.y - 350:
			var t = ($rumbling_timer.time_left / $rumbling_timer.wait_time) * 2 * PI 
			ball.apply_force(Vector2.UP * sin(t*10) * 5200 + Vector2.LEFT*500, Vector2.DOWN*50) 

func free_bottom_ball():
	var max_y: int = -99999
	var max_ball = -1
	for ball_idx in gacha_balls.size():
		if gacha_balls[ball_idx] && max_y < gacha_balls[ball_idx].global_position.y:
			max_ball = ball_idx
			max_y = gacha_balls[ball_idx].global_position.y
			
	if max_ball > -1:
		gacha_balls[max_ball].queue_free()
		gacha_balls[max_ball] = null
		
	
	
func _physics_process(delta: float) -> void:
	if rolling:
		mix()
		$Button/TextureRect.rotation_degrees += 5.2
		curr_rot = $Button/TextureRect.rotation
		if $Button/TextureRect.rotation_degrees > 80:
			$Button/TextureRect.rotation_degrees = 80
		Sounds.music_title.volume_db = -20
	else:
		Sounds.music_title.volume_db = -14


func _on_rumbling_timer_timeout() -> void:
	rolling = false
	$Button/TextureRect.rotation = curr_rot
	$waitabit.start()

# --- ---- ---- ---

func _on_waitabit_timeout() -> void:
	call_deferred("free_bottom_ball")
	
	Persistant.persistant_data["gem_count"] -= Gacha.GACHA_ROLL_COST
	$curr_gems.text = str(Persistant.persistant_data["gem_count"])
	
	var roll = Gacha.roll()
	var item_type: int = roll.x
	var item = roll.y
		
	Persistant.persistant_data[["gacha_weapons","gacha_skins","gacha_items"][item_type]].append(item)
	Persistant.save_to_json(Persistant.game_save_location, Persistant.persistant_data)

	$TextureRect3/TextureRect.set_display(item_type,item)
	$AnimationPlayer.play("play_party")
	Sounds.play_yippie($AudioListener2D.global_position)
	Sounds.play_yippie($AudioListener2D.global_position)
	Sounds.play_yippie($AudioListener2D.global_position)

	$Label.text = str(item_type) + " W|S|I " + str(item)


func _on_button_2_button_up() -> void:
	if Globals.on_win_screen:
		Globals.win_screen()
	else:
		Globals.title_screen()
	self.queue_free()

func _on_button_2_mouse_entered() -> void:
	$Button2/TextureRect.rotation = -0.2
	Sounds.play_fwoot2($AudioListener2D.global_position)
	

func _on_button_2_mouse_exited() -> void:
	$Button2/TextureRect.rotation = 0

var curr_rot = 0.0
func _on_button_mouse_entered() -> void:
	if !rolling:
		$Button/TextureRect.rotation = 0.5
		curr_rot = 0.5
	Sounds.play_fwoot2($AudioListener2D.global_position)


func _on_button_mouse_exited() -> void:
	if !rolling:
		$Button/TextureRect.rotation = 0.0
		curr_rot = 0.0


func _on_button_pressed() -> void:
	if !rolling:
		if Persistant.persistant_data["gem_count"] >= Gacha.GACHA_ROLL_COST:
			if !Gacha.all_collected():
				rolling = true
				$rumbling_timer.call_deferred("start")
			else:
				print("gg u have them all")
			$curr_gems.text = str(Persistant.persistant_data["gem_count"])
		else:
			$AnimationPlayer.play("no_gem")
			Sounds.play_oof_e($AudioListener2D.global_position)
			


func _on_texture_button_pressed() -> void:
	if randi_range(0,100) > 85:
		Sounds.play_oof_e(Vector2.ONE*800)
	else:
		Sounds.play_cling(Vector2.ONE*800)


func _on_timer_timeout() -> void:
	if rolling:
		$Timer.wait_time = randf_range(0.3,1)
		Sounds.play_clong($AudioListener2D.global_position)
