extends TextureRect

func _ready() -> void:
	if Persistant.settings["weapon_target_method"] == 0:
		$TextureButton3/plyms.visible = true
		$TextureButton3/scrms.visible = false
	else:
		$TextureButton3/plyms.visible = false
		$TextureButton3/scrms.visible = true
		
	$HSlider.value = Persistant.settings["master_vol"]
	$HSlider2.value = Persistant.settings["music_vol"]
	$HSlider3.value = Persistant.settings["sfx_vol"]


func _on_texture_button_pressed() -> void:
	Persistant.clear_save()
	Persistant.settings = Persistant.settings_default.duplicate(true)
	Persistant.persistant_data = Persistant.persistant_data_default.duplicate(true)
	_ready()

func _on_texture_button_mouse_entered() -> void:
	$TextureButton/TextureRect.rotation_degrees = -7.0
	Sounds.play_fwoot2(global_position)


func _on_texture_button_mouse_exited() -> void:
	$TextureButton/TextureRect.rotation_degrees = -15.0


func _on_texture_button_2_mouse_entered() -> void:
	$TextureButton2/TextureRect.rotation_degrees = 2
	Sounds.play_fwoot2(global_position)


func _on_texture_button_2_mouse_exited() -> void:
	$TextureButton2/TextureRect.rotation_degrees = -5.0


func _on_texture_button_2_pressed() -> void:
	if Globals.player_node:
		Globals.player_ui.visible = true
		Globals.player_node.get_node("Camera2D").enabled = true
	Persistant.save_to_json(Persistant.settings_save_location,Persistant.settings)
	self.queue_free()

func _on_texture_button_3_pressed() -> void:
	Sounds.play_yippie(global_position+Vector2.DOWN*500)
	if Persistant.settings["weapon_target_method"] == 0:
		Persistant.settings["weapon_target_method"] = 1
	else:
		Persistant.settings["weapon_target_method"] = 0
		
	$TextureButton3/plyms.visible = !$TextureButton3/plyms.visible
	$TextureButton3/scrms.visible = !$TextureButton3/scrms.visible
	Persistant.save_to_json(Persistant.settings_save_location,Persistant.settings)


func _on_texture_button_3_mouse_entered() -> void:
	$TextureButton3/plyms.rotation_degrees = -6
	$TextureButton3/scrms.rotation_degrees = -6
	Sounds.play_fwoot2(global_position)


func _on_texture_button_3_mouse_exited() -> void:
	$TextureButton3/plyms.rotation_degrees = 0
	$TextureButton3/scrms.rotation_degrees = 0


func _on_h_slider_value_changed(value: float) -> void:
	Persistant.settings["master_vol"] = value
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), value/50.0)

func _on_h_slider_2_value_changed(value: float) -> void:
	Persistant.settings["music_vol"] = value
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), value/50.0)


func _on_h_slider_3_value_changed(value: float) -> void:
	Persistant.settings["sfx_vol"] = value
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Sfx"), value/50.0)
