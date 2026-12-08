extends TextureRect


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = str(Globals.current_level + 1) + "/" + str(Globals.level_room_count.size())
	Globals.current_level = 0
	Sounds.play_title_music()
	Sounds.play_curse(global_position)


func _on_texture_button_mouse_entered() -> void:
	$TextureButton/TextureRect.rotation = -0.15
	Sounds.play_fwoot2(global_position)


func _on_texture_button_mouse_exited() -> void:
	$TextureButton/TextureRect.rotation = 0


func _on_texture_button_2_mouse_entered() -> void:
	$TextureButton2/TextureRect.rotation_degrees = -25
	Sounds.play_fwoot2(global_position)


func _on_texture_button_2_mouse_exited() -> void:
	$TextureButton2/TextureRect.rotation_degrees = -14.4


func _on_texture_button_3_mouse_entered() -> void:
	$TextureButton3/TextureRect.rotation_degrees = -10.0
	Sounds.play_fwoot2(global_position)


func _on_texture_button_3_mouse_exited() -> void:
	$TextureButton3/TextureRect.rotation_degrees = 10.0

func _on_texture_button_pressed() -> void:
	get_tree().quit()

func _on_texture_button_2_pressed() -> void:
	self.queue_free()
	Globals.title_screen()
	
func _on_texture_button_3_pressed() -> void:
	self.queue_free()
	Globals.loadout_screen()
