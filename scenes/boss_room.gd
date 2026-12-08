extends Node2D

var spawner_rsrcs = preload("res://entities/enemies/enemy_spawn_area.tscn")

var room_size = Vector2i(16, 10)
@export var room_positions: Array[Vector2i] = [Vector2i(0, 0)]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	var group_id_current = 0
	for room_pos in room_positions:
		EnemySpawnArea.group_member_count = 0
		var room_center = $TileMapLayer.map_to_local(room_pos * room_size + room_size/ 2) / 2 - Vector2(355, 355) / 4
		var spawner = spawner_rsrcs.instantiate()
		
		spawner.position = room_center
		spawner.group_id = group_id_current
		
		var box = spawner.get_node("CollisionShape2D")
		
		spawner.group_shared_state = \
			{
			 "player_inside": [0],
			 "all_enemies_defeated": [0],
			 "cam_limits": [box.global_position - box.shape.size/2, box.global_position + box.shape.size/2],
			}
		
		spawner.spawned_enemies = false
		spawner.is_enemy_challenge_room = false
		spawner.is_puzzle_room = false
		spawner.add_to_group(EnemySpawnArea.GROUP_PREFIX + str(group_id_current))
		add_child(spawner)
		
		group_id_current+=1
		
	Globals.current_level_node = self
	
	if not Sounds.music.is_playing():
			Sounds.play_game_music()
	
	if has_node("Boss"):
		Sounds.music.pitch_scale = 2.0
		if randi_range(0,100) > 50:
			$Boss.queue_free()
			Globals.boss = $Boss2
		else:
			$Boss2.queue_free()
			Globals.boss = $Boss


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !Globals.boss:
		Sounds.music.pitch_scale = move_toward(Sounds.music.pitch_scale, 1.0, delta)
		if has_node("BossDoor"):
			get_node("BossDoor").queue_free()
		if Globals.player_node.hp < 0:
			Globals.player_node.hp = 1
	if !has_node("Ankh") && has_node("Tut") && get_node("Tut").visible:
		$Tut.visible = false


func _on_area_2d_body_entered(body: Node2D) -> void:
	Globals.game_quit()
	self.queue_free()
