extends Control

func _ready() -> void:
	var gotten_gacha_count: int = Persistant.persistant_data["gacha_items"].size()
	$NoTools.visible = (gotten_gacha_count == 0)
	
	$CharaCarousel.unlocked_elements = Persistant.persistant_data["gacha_skins"] 
	$WeaponCarousel.unlocked_elements = Persistant.persistant_data["gacha_weapons"] 
	
	$WeaponCarousel.selected_idx = Persistant.persistant_data["active_weapon"] 
	$CharaCarousel.selected_idx = Persistant.persistant_data["active_skin"]
	
	$CharaCarousel.update_textures()
	$WeaponCarousel.update_textures()

func _on_button_start_pressed() -> void:
	if $CharaCarousel.is_selected_unlocked() && $WeaponCarousel.is_selected_unlocked():
		Persistant.persistant_data["active_weapon"] = $WeaponCarousel.selected_idx
		Persistant.persistant_data["active_skin"] = $CharaCarousel.selected_idx
		
		Globals.current_level = -1
		Globals.extra_life_used = false
		Globals.next_level()
		self.queue_free()
	else:
		Sounds.play_oof_e($AudioListener2D.global_position)



func _on_button_back_pressed() -> void:
	if Globals.on_win_screen:
		Globals.win_screen()
	else:
		Globals.title_screen()
	self.queue_free()


func _on_button_back_mouse_entered() -> void:
	$ButtonBack/TextureRect.rotation = -0.2
	Sounds.play_fwoot2(global_position)

func _on_button_back_mouse_exited() -> void:
	$ButtonBack/TextureRect.rotation = 0


func _on_button_start_mouse_entered() -> void:
	$ButtonStart/TextureRect.rotation = -0.25
	Sounds.play_fwoot2(global_position)

func _on_button_start_mouse_exited() -> void:
	$ButtonStart/TextureRect.rotation = 0


func _on_chara_carousel_carousel_update() -> void:
	Persistant.persistant_data["active_skin"] = $CharaCarousel.selected_idx
	Persistant.save_to_json(Persistant.game_save_location, Persistant.persistant_data)


func _on_weapon_carousel_carousel_update() -> void:
	Persistant.persistant_data["active_weapon"] = $WeaponCarousel.selected_idx
	Persistant.save_to_json(Persistant.game_save_location, Persistant.persistant_data)
