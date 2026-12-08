extends Node

var current_level = 0
var exit_choice_step = 5
var level_room_count = [3, 7, 12, 15, 20, 5, 9, 14, 17, 22, 7, 12, 16, 20, 30]

var on_win_screen = false

var lvl = preload("res://scenes/level.tscn")
var tutorial_lvl = preload("res://scenes/tutorial.tscn")
var boss_lvl = preload("res://scenes/boss_room.tscn")
var gmov = preload("res://scenes/gameover.tscn")
var tit = preload("res://scenes/titlescreen.tscn")
var loadout = preload("res://scenes/loadout.tscn")
var gacha = preload("res://scenes/gacha_machine.tscn")
var win = preload("res://scenes/win.tscn")
var setin = preload("res://scenes/settings.tscn")

var extra_life_used = false
var player_gems = -1
var player_current_hp = -1
var inventory = [-1,-1,-1]
var enemies_defeated_count = 0
var perm_shield = false
var curse_cap = -1
var minimap = null
var player_node = null
var player_ui = null
var boss = null
var current_level_node = null
var level_node = null

func get_lvl_inst():
	return lvl.instantiate()

func bezier_curve(start: Vector2, mid: Vector2, end: Vector2, t_lerp: float) -> Vector2:
	t_lerp = clampf(t_lerp, 0.0, 1.0)
	var lerp0 = lerp(start, mid, t_lerp)
	var lerp1 = lerp(mid, end, t_lerp)
	return lerp(lerp0, lerp1, t_lerp)

func next_level():
	boss = null
	player_node = null

		
	if not Sounds.music.is_playing():
		Sounds.play_game_music()
	current_level = 4
	
	if get_tree().get_root().has_node("titlescreen"):
		get_tree().get_root().get_node("titlescreen").queue_free()
		enemies_defeated_count = 0
		
	# Remove old level
	if current_level_node:
		current_level_node.queue_free()
		await current_level_node.tree_exited
	
	if player_ui:
		player_ui.yn_dialog_requesting_node = null
		if minimap:
			minimap.visible = true
			minimap.clear()
		
	# Instantiate new level
	current_level_node = get_lvl_inst()
	get_tree().get_root().add_child.call_deferred(current_level_node)


func boss_level():
	if player_ui:
		player_ui.yn_dialog_requesting_node = null
		if minimap:
			minimap.visible = false
			minimap.clear()
	
	# Remove old level
	if current_level_node:
		current_level_node.queue_free()
		await current_level_node.tree_exited	

	get_tree().get_root().add_child.call_deferred(boss_lvl.instantiate())

func game_over():
	enemies_defeated_count = 0
	if player_ui:
		player_ui.queue_free()
	Sounds.music.stop()
	perm_shield = false
	inventory = [-1,-1,-1]
	player_gems = -1
	# get the parent of level
	if current_level_node:
		current_level_node.queue_free()
		await current_level_node.tree_exited
			
	get_tree().get_root().add_child.call_deferred(gmov.instantiate())

func game_quit():
	enemies_defeated_count = 0
	if player_ui:
		player_ui.queue_free()
	Sounds.music.stop()
	perm_shield = false
	inventory = [-1,-1,-1]
	player_gems = -1
	
	# get the parent of level
	if current_level_node:
		current_level_node.queue_free()
		await current_level_node.tree_exited
			
	title_screen()

func title_screen():
	get_tree().get_root().add_child.call_deferred(tit.instantiate())
	
func tutorial():
	enemies_defeated_count = 0
	get_tree().get_root().add_child.call_deferred(tutorial_lvl.instantiate())
	
func loadout_screen():
	get_tree().get_root().add_child.call_deferred(loadout.instantiate())
	
func gacha_screen():
	get_tree().get_root().add_child.call_deferred(gacha.instantiate())
	
func setting_screen():
	get_tree().get_root().add_child.call_deferred(setin.instantiate())
	
func win_screen():
	on_win_screen = true
	if player_ui != null:
		player_ui.queue_free()
		player_ui = null
		
	perm_shield = false
	# get the parent of level
	var levelll = null
	for c in get_tree().get_root().get_children():
		if c.get_name().contains("level") || c.is_class("Level"):
			levelll = c
			
	get_tree().get_root().add_child.call_deferred(win.instantiate())
	if (levelll != null):
		levelll.queue_free()
