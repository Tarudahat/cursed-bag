extends Area2D
class_name EnemySpawnArea

static var enemy_resources: Dictionary
static var enemy_resources_data: Dictionary[String, Dictionary]
const enemy_resource_blacklist: PackedStringArray = ["bullet.tscn", "mage_beam.tscn", "rocket.tscn", "char_enemy.tscn", "enemy_spawn_area.tscn", "static_enemy.tscn", "spike.tscn"]

static var puzzle_resources: Dictionary
static var door_resources: Dictionary
var count_puzzle: Resource = preload("res://entities/terrain/puzzles/count_puzzle.tscn")

static var GROUP_PREFIX: String = "group_area_"
var group_id: int

static var group_member_count: int = 0
var group_member_idx: int

var group_shared_state: Dictionary

var should_spawn_enemies: bool = false
var spawned_enemies: bool = false
var owned_enemies = []

var is_enemy_challenge_room: bool = false
var is_puzzle_room: bool = false
var is_locked_room_puzzle: bool = false
var key: Node = null
var is_count_puzzle_room: bool = false

var puzzle_fails: int = 0
var puzzle: Node = null

var doors_cleared: bool = false
var door_instances: Array

func load_resources(directory: String, rsrcs_dict: Dictionary, blacklist: PackedStringArray = []) -> void:
	if rsrcs_dict.is_empty():
		var rsrcs = ResourceLoader.list_directory(directory)
		for res in rsrcs:
			if res.ends_with(".tscn") && not (res in blacklist):
				rsrcs_dict[res.get_basename()] = load(directory + "/" + res)

func get_enemy_resources_data(rsrcs_dict: Dictionary, output_dict: Dictionary[String, Dictionary]) -> void:
	if output_dict.is_empty():
		for res in rsrcs_dict:
			output_dict[res] = {}
			for data_name in ["enemy_type", "min_spawn_count", "max_spawn_count", "dungeon_lvl_appear"]:
				var inst = rsrcs_dict[res].instantiate()
				output_dict[res][data_name] = inst.get(data_name)
				inst.queue_free()
		
func _ready() -> void:
	# assign group member idx
	group_member_idx = group_member_count

	load_resources("res://entities/enemies", enemy_resources, enemy_resource_blacklist)
	load_resources("res://entities/terrain/puzzles", puzzle_resources, ["count_puzzle.tscn"])
	load_resources("res://entities/terrain/doors", door_resources)
	
	get_enemy_resources_data(enemy_resources, enemy_resources_data)
	# set cam boundaries for group
	var min_vec: Vector2 = group_shared_state["cam_limits"][0]
	var max_vec: Vector2 = group_shared_state["cam_limits"][1]

	var collision_shape_extent = $CollisionShape2D.shape.size / 2
	min_vec = Vector2(min(min_vec.x, position.x - collision_shape_extent.x), min(min_vec.y, position.y - collision_shape_extent.y))
	group_shared_state["cam_limits"][0] = min_vec
	
	max_vec = Vector2(max(max_vec.x, position.x + collision_shape_extent.x), max(max_vec.y, position.y + collision_shape_extent.y))
	group_shared_state["cam_limits"][1] = max_vec

	group_member_count += 1

func activate_or_spawn_enemies():
	if spawned_enemies:
		$ActivationTimer.start()
	else:
		should_spawn_enemies = true

func deactivate_enemies():
	$ActivationTimer.stop()
	for enemy in owned_enemies:
		if enemy != null:
			enemy.set_process(false)
			enemy.set_physics_process(false)

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		group_shared_state["player_inside"][group_member_idx] = 1
		get_tree().call_group(GROUP_PREFIX + str(group_id), "activate_or_spawn_enemies")

		# set camera vars for screen change
		if !body.screen_change_cam_target_set && body.should_change_screen_target && body.moved_room:
			body.screen_change_cam_target = global_position
			body.get_node("Camera2D").global_position = body.get_node("Camera2D").get_screen_center_position()
			body.screen_change_cam_target_set = true
			
		body.group_cam_limits = group_shared_state["cam_limits"]
		
func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		group_shared_state["player_inside"][group_member_idx] = 0
		if Globals.minimap:
			Globals.minimap.clear_pin(global_position)
		if group_shared_state["player_inside"].count(1) == 0: # player left all of them safe to deactivate
			get_tree().call_group(GROUP_PREFIX + str(group_id), "deactivate_enemies")
		
func _process(_delta: float) -> void:
	if spawned_enemies && is_enemy_challenge_room && !doors_cleared:
		group_shared_state["all_enemies_defeated"][group_member_idx] = int(owned_enemies.is_empty() || !owned_enemies.any(func(enemy): return is_instance_valid(enemy)))
		if group_shared_state["all_enemies_defeated"].count(0) == 0:
			clear_doors()

	if should_spawn_enemies:
		
		if !is_puzzle_room || is_locked_room_puzzle:
			spawn_enemies()
			deactivate_enemies()
			$ActivationTimer.start()
			
		should_spawn_enemies = false
		spawned_enemies = true

		if Globals.level_node:
			if is_enemy_challenge_room:
				spawn_enemy_doors()
			elif is_puzzle_room:
				spawn_bridge_room_doors()
				if !is_locked_room_puzzle:
					spawn_puzzle()
				

func get_spawnable(enemy_type: CharEnemy.EnemyType) -> Array[String]:
	return enemy_resources_data.keys().filter(func(name): return enemy_resources_data[name]["enemy_type"] == enemy_type as int && Globals.current_level >= enemy_resources_data[name]["dungeon_lvl_appear"])

func spawn_enemies():
	if Globals.level_node:
		# DPS & support
		var max_enemy_room_count: int = min(5 + round(Globals.current_level/2.4), 20)
		
		var dps_count: int = max(floor(max_enemy_room_count * 0.70) - randi_range(0, 5), CharEnemy.min_spawn_count_base)
		var sup_count: int = max(max_enemy_room_count - dps_count - randi_range(0, 5), 0)
		
		
		for enemy_type in CharEnemy.EnemyType.values():
			var spawnable_enemies: Array[String] = get_spawnable(enemy_type)
			
			var requested_spawn_count: int = -1
			if enemy_type == CharEnemy.EnemyType.DPS:
				requested_spawn_count = dps_count
			else:
				requested_spawn_count = sup_count
			
			if "spear_crab" in spawnable_enemies && "turret" in spawnable_enemies:
				spawnable_enemies.erase("turret")
			
			var enemies_spawned_per_enemy: Dictionary
			for enemy in spawnable_enemies:
				enemies_spawned_per_enemy[enemy] = 0

			var enemies_spawned = 0
			while enemies_spawned < requested_spawn_count && spawnable_enemies.size() > 0:
				var enemy_to_spawn: String = spawnable_enemies[randi_range(0, max(spawnable_enemies.size() - 1, 0))]
				
				var min_spawn: int = min(enemy_resources_data[enemy_to_spawn]["min_spawn_count"], requested_spawn_count - enemies_spawned)
				var max_spawn: int = min(enemy_resources_data[enemy_to_spawn]["max_spawn_count"], requested_spawn_count - enemies_spawned)
				
				var specific_enemy_spawn_count = 0
				var enemy_max = randi_range(min_spawn, max_spawn)
				
				while specific_enemy_spawn_count < enemy_max:
					var spawn_pos = global_position + Vector2(randf_range(-1, 1) * 100 * Globals.level_node.room_size.x / 2.0, randf_range(-1, 1) * 100 * Globals.level_node.room_size.y / 2.0)
					
					if !Globals.level_node.is_in_wall_or_hole(spawn_pos) && spawn_pos.distance_to(Globals.player_node.global_position) > 600:
						var enemy_inst = enemy_resources[enemy_to_spawn].instantiate()
						enemy_inst.global_position = spawn_pos
						
						if enemy_inst.get("init_pos"):
							enemy_inst.init_pos = spawn_pos
						
						owned_enemies.append(enemy_inst)
						get_parent().add_child(enemy_inst)
						
						specific_enemy_spawn_count += 1
						enemies_spawned += 1
						enemies_spawned_per_enemy[enemy_to_spawn] += 1
						
						if enemies_spawned_per_enemy[enemy_to_spawn] >= max_spawn:
							spawnable_enemies.erase(enemy_to_spawn)
		

#### Bridge Room Doors ####

func spawn_bridge_room_doors() -> void:
	#check neigbours -> diff partition? -> place door 
	var map_room_coord: Vector2i = Globals.level_node.global_to_room_on_map(global_position)
	var map_room_partition: int = Globals.level_node.map[map_room_coord.y][map_room_coord.x].w

	for door_data in Globals.level_node.room_door_data[group_id]:
		var door_pos = door_data[0]
		var door_dir = door_data[1]

		# quick and dirty, disgusting way to only spawn doors for the puzzle part of fused rooms
		if door_pos.distance_to(global_position) < 1680:
			if map_room_coord.y + door_dir.y >= 0 && map_room_coord.y + door_dir.y < Globals.level_node.map_size.y \
			 && map_room_coord.x + door_dir.x >= 0 && map_room_coord.x + door_dir.x < Globals.level_node.map_size.x:
				var tile = Globals.level_node.map[map_room_coord.y + door_dir.y][map_room_coord.x + door_dir.x]
				if tile && tile.w > map_room_partition:
					var door_inst = null
					if is_locked_room_puzzle:
						if door_instances.size() == 0:
							door_inst = door_resources["locked_door"].instantiate()
					else:
						door_inst = door_resources["puzzle_door"].instantiate()
					door_inst.direction = door_dir
					door_instances.append(door_inst)
					door_inst.global_position = door_pos
					get_parent().add_child(door_inst)

func spawn_puzzle():
	# choose a puzzle
	if is_count_puzzle_room:
		puzzle = count_puzzle.instantiate()
	else:
		puzzle = puzzle_resources.values()[randi_range(0, puzzle_resources.size()-1)].instantiate()
				
	puzzle.global_position = global_position
	puzzle.puzzle_succeeded.connect(clear_doors)
	puzzle.puzzle_failed.connect(handle_puzzle_fail)
	get_parent().add_child(puzzle)	

func handle_puzzle_fail():
	if puzzle_fails == 0:
		call_deferred("spawn_enemies")
		Sounds.play_curse(global_position + Vector2.UP * 500)
	elif puzzle_fails == 1:
		if Persistant.is_gacha_item_equipped(Gacha.GachaItems.ProfHat):
			puzzle.emit_signal("puzzle_succeeded")
			if puzzle.get("puzzle_finished"):
				puzzle.puzzle_finished = true
				
	puzzle_fails += 1

#### Enemy challenge room doors ####

func spawn_enemy_doors() -> void:
	for door_data in Globals.level_node.room_door_data[group_id]:
		var door_pos = door_data[0]
		var door_dir = door_data[1]
		
		var door_inst = door_resources["enemy_door"].instantiate()

		door_instances.append(door_inst)
		door_inst.global_position = door_pos
		door_inst.direction = door_dir
		get_parent().add_child(door_inst)

func clear_doors() -> void:
	Sounds.unlock.global_position = global_position
	Sounds.unlock.play()
	
	for door in door_instances:
		if door:
			door.queue_free()
	doors_cleared = true

func _on_activation_timer_timeout() -> void:
	for enemy in owned_enemies:
		if enemy != null:
			enemy.set_process(true)
			enemy.set_physics_process(true)
