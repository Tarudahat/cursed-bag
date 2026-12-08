extends TextureRect

func _ready() -> void:
	if Persistant.persistant_data.has("gem_count"):
		$Label.text = str(Persistant.persistant_data["gem_count"])
	Sounds.play_title_music()

func _on_button_pressed() -> void:	
	Globals.loadout_screen()
	self.queue_free()

func _on_button_2_pressed() -> void:
	Globals.gacha_screen()
	self.queue_free()

func _on_button_3_pressed() -> void:
	Globals.tutorial()
	self.queue_free()


func _on_button_4_pressed() -> void:
	get_tree().quit()


func _on_button_3_mouse_entered() -> void:
	$Button3/TextureRect.rotation = -0.3
	Sounds.play_fwoot2(global_position)

func _on_button_2_mouse_entered() -> void:
	$Button2/TextureRect.rotation = -0.3
	Sounds.play_fwoot2(global_position)


func _on_button_mouse_entered() -> void:
	$Button/TextureRect.rotation = -0.3
	Sounds.play_fwoot2(global_position)


func _on_button_4_mouse_entered() -> void:
	$Button4/TextureRect.rotation = -0.3
	Sounds.play_fwoot2(global_position)


func _on_button_5_mouse_entered() -> void:
	$Button5/TextureRect.rotation = -0.3
	Sounds.play_fwoot2(global_position)


func _on_button_3_mouse_exited() -> void:
	$Button3/TextureRect.rotation = 0


func _on_button_2_mouse_exited() -> void:
	$Button2/TextureRect.rotation = 0


func _on_button_mouse_exited() -> void:
	$Button/TextureRect.rotation = 0


func _on_button_4_mouse_exited() -> void:
	$Button4/TextureRect.rotation = 0


func _on_button_5_mouse_exited() -> void:
	$Button5/TextureRect.rotation = 0


func _on_button_5_pressed() -> void:
	Globals.setting_screen()


func _on_texture_button_pressed() -> void:
	if randi_range(0,100) > 85:
		Sounds.play_oof_e(global_position)
	else:
		Sounds.play_cling(global_position)
