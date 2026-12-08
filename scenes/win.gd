extends TextureRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = str(Globals.player_gems)
	if Globals.player_gems < 50:
		$Label2.text = "F"
	elif Globals.player_gems < 200:
		$Label2.text = "C"
	elif Globals.player_gems < 500:
		$Label2.text = "B"
	elif Globals.player_gems < 750:
		$Label2.text = "A"
	elif Globals.player_gems < 950:
		$Label2.text = "S"
	else:
		$Label2.text = "S+"
	
	$Label3.text = str(Globals.enemies_defeated_count)
	$Label4.text = str(Globals.current_level + 1) + "/" + str(Globals.level_room_count.size())
	$Label6.text = "+" + str(Globals.player_gems)
	
	if Persistant.persistant_data["gem_count"]:
		$Label5.text = str(Persistant.persistant_data["gem_count"])
	
	Persistant.persistant_data["gem_count"] += Globals.player_gems
	Globals.player_gems = 0
	Persistant.save_to_json(Persistant.game_save_location, Persistant.persistant_data)

	if !Globals.on_win_screen:
		Sounds.play_yippie($AudioListener2D.global_position)
		Sounds.play_yippie($AudioListener2D.global_position)
		Sounds.play_yippie($AudioListener2D.global_position)
	Globals.on_win_screen = true
	Sounds.play_title_music()


func _on_texture_button_mouse_entered() -> void:
	$TextureButton/TextureRect.rotation = -0.3
	Sounds.play_fwoot2(global_position)

func _on_texture_button_mouse_exited() -> void:
	$TextureButton/TextureRect.rotation = 0

func _on_texture_button_pressed() -> void:
	Globals.gacha_screen()
	self.queue_free()

func _on_texture_button_2_pressed() -> void:
	Globals.loadout_screen()
	self.queue_free()

func _on_texture_button_2_mouse_entered() -> void:
	$TextureButton2/TextureRect.rotation -= 0.3
	Sounds.play_fwoot2(global_position)

func _on_texture_button_2_mouse_exited() -> void:
	$TextureButton2/TextureRect.rotation_degrees = 12.0

func _on_texture_button_3_pressed() -> void:
	Globals.on_win_screen = false
	Globals.title_screen()
	self.queue_free()

func _on_texture_button_3_mouse_entered() -> void:
	$TextureButton3/TextureRect.rotation -= 0.2
	Sounds.play_fwoot2(global_position)

func _on_texture_button_3_mouse_exited() -> void:
	$TextureButton3/TextureRect.rotation_degrees = -15.0


func _on_texture_button_4_pressed() -> void:
	if randi_range(0,100) > 85:
		Sounds.play_oof_e(global_position)
	else:
		Sounds.play_cling(global_position)
