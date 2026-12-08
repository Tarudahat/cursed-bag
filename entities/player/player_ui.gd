extends Control

var yn_dialog_requesting_node: Node = null
var has_map: bool = false

var laughed_25 = false
var laughed_40 = false
var laughed_70 = false
var laughed_max = false

func _ready() -> void:
	Globals.player_ui = self
	Globals.minimap = $minimap
	$BossBar.visible = false
	
	has_map = Persistant.is_gacha_item_equipped(Gacha.GachaItems.Map)
	
	$PanelContainer2/GEM_BAR.set_size(Vector2(0.01, 0.01), false)
	$PanelContainer/HP_BAR.set_size(Vector2(0.01, 0.01), false)
	
	if Globals.player_node:
		var uses_sword = Globals.player_node.active_weapon == Gacha.GachaWeapons.SwordAndShield
		var uses_gun = Globals.player_node.active_weapon == Gacha.GachaWeapons.Gun
		$curbar/Sword25.visible = uses_sword
		$curbar/Sword40.visible = uses_sword
		$curbar/Gun40.visible = uses_gun
		$curbar/Spear40.visible = !uses_sword && !uses_gun


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Globals.player_node:
		var level_prog_str = str(Globals.current_level + 1) + "/" + str(Globals.level_room_count.size())
		$PauseMenu/Label.text = level_prog_str
		$PauseMenu/Label2.text = level_prog_str
		$PauseMenu/Label3.text = level_prog_str
		
		if Input.is_action_just_pressed("ui_menu") && !$YesNoDialog.visible && !$AnimationPlayer.is_playing():
			$PauseMenu.visible = !$PauseMenu.visible
			get_tree().paused = $PauseMenu.visible
			
		if get_tree().paused || $AnimationPlayer.is_playing():
			Sounds.music.volume_db = -30
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Sounds.music.volume_db = -20
			Input.mouse_mode = Input.MOUSE_MODE_CONFINED
		
		if Globals.level_node && has_map:
			$minimap.draw_pin(Globals.player_node.global_position)
		else:
			$minimap.visible = false
		
		if Globals.boss:
			$BossBar.visible = true
			$BossBar.max_value = Globals.boss.max_hp
			$BossBar.value = Globals.boss.hp
		else:
			$BossBar.value = 0.0
			$BossBar.visible = false
		
		var curse_cap = Globals.player_node.curse_cap
		var gems = Globals.player_node.gems
		var hp = Globals.player_node.hp
		var hp_max = Globals.player_node.max_hp
		
		var curse_percentage: float = (min(gems, curse_cap) as float / curse_cap as float)
		var inv_curse_percentage: float = 1.0 - curse_percentage
		
		var curse_hp = Globals.player_node.hp_min + inv_curse_percentage * (hp_max - Globals.player_node.hp_min)
		var curse_atk = Globals.player_node.atk_min + inv_curse_percentage * (Globals.player_node.atk_max - Globals.player_node.atk_min )
		

		
		if curse_percentage < 0.25:
			laughed_25 = false
		if curse_percentage >= 0.25 && Globals.player_node.active_weapon == Gacha.GachaWeapons.SwordAndShield && !laughed_25:
			Sounds.play_curse(Globals.player_node.global_position)
			laughed_25 = true
			
		if curse_percentage < 0.40:
			laughed_40 = false
		elif !laughed_40:
			Sounds.play_curse(Globals.player_node.global_position)
			laughed_40 = true
			
		if curse_percentage < 0.70:
			laughed_70 = false
		elif !laughed_70:
			Sounds.play_curse(Globals.player_node.global_position)
			laughed_70 = true
		
		if curse_percentage < 1.0:
			laughed_max = false
		elif !laughed_max:
			Sounds.play_curse(Globals.player_node.global_position)
			laughed_max = true
		
		$curbar/Sword25/Sprite2D2.visible = curse_percentage >= 0.25
		$curbar/Sword40/Sprite2D2.visible = curse_percentage >= 0.40
		$curbar/Spear40/Sprite2D2.visible = curse_percentage >= 0.40
		$curbar/Gun40/Sprite2D2.visible = curse_percentage >= 0.40
		$curbar/_70/Sprite2D2.visible = curse_percentage >= 0.70
		$curbar/Max/Sprite2D2.visible = curse_percentage >= 1.00
		
		$PanelContainer2/GEM_BAR.text = str(int(gems))
		$PanelContainer/HP_BAR.text = \
		str(int(hp)) + "/" + str(int(round(curse_hp)))
			
		$curbar.value = gems * 0.78
		$curbar.max_value = curse_cap * 0.78


func _on_quit_button_button_up() -> void:
	get_tree().paused = false
	Globals.game_quit()
	
func _on_continue_button_button_up() -> void:
	get_tree().paused = false
	$PauseMenu.visible = false
	


func _on_continue_button_mouse_entered() -> void:
	$PauseMenu/ContinueButton/TextureRect.rotation = -0.3
	if Globals.player_node:
		Sounds.play_fwoot2(Globals.player_node.global_position)


func _on_continue_button_mouse_exited() -> void:
	$PauseMenu/ContinueButton/TextureRect.rotation = 0


func _on_option_button_mouse_entered() -> void:
	$PauseMenu/OptionButton/TextureRect2.rotation = 0.3
	if Globals.player_node:
		Sounds.play_fwoot2(Globals.player_node.global_position)


func _on_option_button_mouse_exited() -> void:
	$PauseMenu/OptionButton/TextureRect2.rotation_degrees = 0.0


func _on_quit_button_mouse_entered() -> void:
	$PauseMenu/QuitButton/TextureRect3.rotation = -0.15
	if Globals.player_node:
		Sounds.play_fwoot2(Globals.player_node.global_position)

func _on_quit_button_mouse_exited() -> void:
	$PauseMenu/QuitButton/TextureRect3.rotation_degrees = 10


func _on_option_button_pressed() -> void:
	visible = false
	Globals.player_node.get_node("Camera2D").enabled = false
	Globals.setting_screen()

func _on_yes_button_mouse_entered() -> void:
	$YesNoDialog/YesButton/TextureRect.rotation_degrees = -13.0
	if Globals.player_node:
		Sounds.play_fwoot2(Globals.player_node.global_position)
		
func _on_yes_button_mouse_exited() -> void:
	$YesNoDialog/YesButton/TextureRect.rotation_degrees = 6


func _on_no_button_mouse_entered() -> void:
	$YesNoDialog/NoButton/TextureRect2.rotation_degrees = 10.0
	if Globals.player_node:
		Sounds.play_fwoot2( Globals.player_node.global_position)
		
func _on_no_button_mouse_exited() -> void:
	$YesNoDialog/NoButton/TextureRect2.rotation_degrees = 0


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"fade_in":
			if Globals.boss:
				Globals.boss.process_mode = Node.PROCESS_MODE_PAUSABLE
		"wait":
			$AnimationPlayer.play("fade_in")
		"fade_out":
			get_tree().paused = false
			Sounds.play_break(global_position)
			$AnimationPlayer.play("wait")
