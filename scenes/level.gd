extends Node2D
class_name Level

@export var rooms = 5
@export var room_size := Vector2i(16, 10)
@export var wall_count := 1
@export var constructions_count := 1

@export var hole_gen_rate := 47
@export var maze_gen_rate := 52
@export var pot_gen_rate := 64
@export var challenge_room_rate := 20
@export var puzzle_gen_rate := 45
@export var puzzle_is_lock_rate := 13
@export var max_pot_count := 14

@export var minimum_rooms_before_bridge_count := 4

var tp_area = preload("res://tp_area.tscn")
var exit = preload("res://scenes/next_lvl.tscn")
var shop = preload("res://scenes/shop.tscn")
var key_rsrc = preload("res://entities/misc/key.tscn")
var pot = preload("res://entities/terrain/pot.tscn")
var countable_rsrc = preload("res://entities/terrain/puzzles/puzzle_props/countable.tscn")

var enemy_spawner = preload("res://entities/enemies/enemy_spawn_area.tscn")
var spawned_mobs = false

var room_buf := []
var walls_buf := []
var constructions_buf := []

var doors_buf := []
var door_placement_buf: Array[Array] = []
var room_door_data: Array[Array] = []
var room_pos_tiles: Array[Vector4i] = []
var room_pos_ends: Array[Vector4i] = []
var key_rooms: Array = []

var bridge_rooms: Array[Vector2i] = []
var countables_count: Array[int] = []
var countable_rooms: Array = []

enum Biome {Default, Maze, Hole}

var exit_room_coord
var exit_node

var map := Array()
var min_coord := Vector2i.MAX
var map_size := Vector2i.ZERO

var starting_room_spawner: Node = null
var fused_rooms_count: int = 0

const door_tiles_src_pos = [Vector2i(0, -2), Vector2i(0, -1), Vector2i(1, -2), Vector2i(1, -1), Vector2i(2, -2), Vector2i(3, -2), Vector2i(2, -1), Vector2i(3, -1)]
const merge_patterns = \
[
	[], # 0 reserved for none
	[Vector3i(0, 0, 1), Vector3i(0, 1, 4), Vector3i(1, 0, 2), Vector3i(1, 1, 3)], # sqr
	
	[Vector3i(0, 0, 10), Vector3i(0, 1, 11)], # straight | e
	[Vector3i(0, 0, 12), Vector3i(0, 1, 13)], # straight | ++
	[Vector3i(0, 0, 25), Vector3i(0, 1, 26)], # straight | oooo
	[Vector3i(0, 0, 17), Vector3i(0, 1, 18)], # straight | bonga
	[Vector3i(0, 0, 7), Vector3i(0, 1, 8)], # straight |
	[Vector3i(0, 0, 23), Vector3i(0, 1, 24)], # straight | hook
	[Vector3i(0, 0, 32), Vector3i(0, 1, 33)], # straight | hook x2
	[Vector3i(0, 0, 34), Vector3i(0, 1, 35)], # straight | = 
	[Vector3i(0, 0, 39), Vector3i(0, 1, 40)], # straight | = 
	[Vector3i(0, 0, 41), Vector3i(0, 1, 42)], # straight | = 
	
	[Vector3i(0, 0, 31), Vector3i(1, 0, 30)], # straight <=>
	[Vector3i(0, 0, 15), Vector3i(1, 0, 14)], # straight - wobble
	[Vector3i(0, 0, 6), Vector3i(1, 0, 5)], # straight -
	[Vector3i(0, 0, 37), Vector3i(1, 0, 36)], # straight -
	[Vector3i(0, 0, 22), Vector3i(1, 0, 21)], # straight - -\
	
	[Vector3i(0, 0, 19)], # single ||
	[Vector3i(0, 0, 16)], # single drop
	[Vector3i(0, 0, 27)], # single + OO
	[Vector3i(0, 0, 28)], # single / /
	[Vector3i(0, 0, 20)], # single |\
	[Vector3i(0, 0, 29)], # single e??
	[Vector3i(0, 0, 9)], # single +
	[Vector3i(0, 0, 38)], # single +
	[Vector3i(0, 0, 0)], # single
]
const merge_rates = \
[
	0,
	20,
	
	15,
	15,
	15,
	15,
	15,
	15,
	15,
	20,
	20,
	20,
	
	15,
	30,
	30,
	30,
	30,
	
	14,
	14,
	14,
	12,
	14,
	14,
	14,
	14,
	100
]

		
func global_to_tilemap(global_coord: Vector2) -> Vector2i:
	var on_tilemap_coord = $tilemap.local_to_map(to_local(global_coord) * 2) * 1.0
	return on_tilemap_coord

func global_to_room(global_coord: Vector2) -> Vector2i:
	var coord = global_to_tilemap(global_coord) / room_size * room_size
	return coord

func global_to_room_on_map(global_coord: Vector2) -> Vector2i:
	var coord = global_to_tilemap(global_coord) * 1.0 / (room_size * 1.0) - min_coord * 1.0
	return coord


func tilemap_to_global(tilemap_coord: Vector2i) -> Vector2:
	return to_global($tilemap.map_to_local(tilemap_coord) * 0.5)


func get_room_pos(v4: Vector4i) -> Vector2i:
	return Vector2i(v4.x, v4.y)

func get_room_partition(v4: Vector4i) -> int:
	return v4.z

func get_room_biome(v4: Vector4i) -> int:
	return v4.w

func place_door(pos: Vector2i, dir: Vector2, tilemap: TileMapLayer = $tilemap):
	var door_pos = tilemap.map_to_local(pos) * 0.5
	var door_dis = 475
	
	var tp = tp_area.instantiate()
	var tp2 = tp_area.instantiate()
	
	# pos -> room tile y, x 

	if dir == Vector2.UP:
		paste_tile_region(pos, doors_buf[2])
		paste_tile_region(pos + Vector2i.UP * 3, doors_buf[3])
		door_pos += Vector2.RIGHT * 84
		door_pos += Vector2.UP * 30
	elif dir == Vector2.DOWN:
		paste_tile_region(pos, doors_buf[3])
		paste_tile_region(pos + Vector2i.DOWN * 3, doors_buf[2])
		door_pos += Vector2.RIGHT * 84
		door_pos += Vector2.DOWN * 30
	elif dir == Vector2.LEFT:
		paste_tile_region(pos, doors_buf[0])
		paste_tile_region(pos + Vector2i.LEFT * 3, doors_buf[1])
		door_pos += Vector2.DOWN * 84
		door_pos += Vector2.LEFT * 84
		door_dis = 356
		tp.dist = 750 - 100
		tp2.dist = 750 - 100
	else: # RIGHT
		paste_tile_region(pos, doors_buf[1])
		paste_tile_region(pos + Vector2i.RIGHT * 3, doors_buf[0])
		door_pos += Vector2.DOWN * 84
		door_pos += Vector2.RIGHT * 84
		door_dis = 356
		tp.dist = 750 - 100
		tp2.dist = 750 - 100
		
	tp.dir = dir.normalized()
	tp.position = door_pos
	tp2.dir = (dir * -1).normalized()
	tp2.position = door_pos + dir * door_dis

	# calc room x, y, entrance, exit
	var door_exit_coord = global_to_room_on_map(tp.position)
	var door_entrance_coord = global_to_room_on_map(tp2.position)
	var exit_room = map[door_exit_coord.y][door_exit_coord.x]
	var entrance_room = map[door_entrance_coord.y][door_entrance_coord.x]

	if exit_room != null:
		room_door_data[exit_room.z].append([tp.position, dir])
		room_door_data[entrance_room.z].append([tp2.position, -1 * dir])

	add_child(tp)
	add_child(tp2)
	
func copy_tile_region(from_pos: Vector2i, region_size: Vector2i, buffer: Array, tilemap: TileMapLayer = $tilemap):
	buffer.clear()

	for x in region_size.x:
		buffer.append([])
		for y in region_size.y:
			var pos = from_pos + Vector2i(x, y)

			var source_id = tilemap.get_cell_source_id(pos)

			if source_id == -1:
				buffer[x].append(null)
			else:
				buffer[x].append({
					"source_id": source_id,
					"atlas_coords": tilemap.get_cell_atlas_coords(pos),
					"alternative": tilemap.get_cell_alternative_tile(pos)
				})
				
func paste_tile_region(to_pos: Vector2i, buffer: Array, tilemap: TileMapLayer = $tilemap):
	if buffer.is_empty():
		return

	for x in buffer.size():
		for y in buffer[0].size():
			var data = buffer[x][y]
			var target = to_pos + Vector2i(x, y)

			if data != null:
				tilemap.set_cell(
					target,
					data.source_id,
					data.atlas_coords,
					data.alternative
				)

func clear_tile_region(from_pos: Vector2i, region_size: Vector2i, tilemap: TileMapLayer = $tilemap):
	for x in region_size.x:
		for y in region_size.y:
			var pos = from_pos + Vector2i(x, y)
			tilemap.erase_cell(pos)

func fill_tile_region(from_pos: Vector2i, region_size: Vector2i, atlas_coord: Vector2i, tilemap: TileMapLayer = $tilemap):
	for x in region_size.x:
		for y in region_size.y:
			var pos = from_pos + Vector2i(x, y)
			tilemap.set_cell(pos, 0, atlas_coord)

func init_map_buffers():
	# copy the door tiles into buffers
	doors_buf.append_array([[], [], [], []])
	copy_tile_region(door_tiles_src_pos[0], Vector2i(1, 2), doors_buf[0])
	copy_tile_region(door_tiles_src_pos[2], Vector2i(1, 2), doors_buf[1])
	copy_tile_region(door_tiles_src_pos[4], Vector2i(2, 1), doors_buf[2])
	copy_tile_region(door_tiles_src_pos[6], Vector2i(2, 1), doors_buf[3])

	# clear door tiles
	for p in door_tiles_src_pos:
		$tilemap.erase_cell(p)

	# copy rooms and walls into buffers	
	copy_tile_region(Vector2i(0, 0), room_size, room_buf)

	for wall in wall_count:
		walls_buf.append([])
		copy_tile_region(Vector2i(0, room_size.y * (1 + wall)), room_size, walls_buf[wall])
	
	# clear wall tiles
	clear_tile_region(Vector2i(0, room_size.y), room_size * Vector2i(1, wall_count))

	# copy constructions into buffers
	for construction in constructions_count:
		constructions_buf.append([])
		copy_tile_region(Vector2i(0, room_size.y * (1 + construction)), room_size, constructions_buf[construction])

	# clear wall tiles
	clear_tile_region(Vector2i(room_size.x, 0), room_size * Vector2i(1, constructions_count))
				
func gen_map_layout():
	var bridge_rooms_tiles: Array[Vector2i] = []
	var non_end_rooms: Array[Vector2i] = []
	var current_room = Vector4i(0, 0, 0, 0)
	room_pos_tiles.append(current_room)

	min_coord = Vector2i.ZERO
	var max_coord = Vector2i.ZERO

	for r in range(1, rooms):
		var dx = 0
		var dy = 0
		var new_room = current_room
		
		# find next room location
		while true:
			dx = 0
			dy = 0
			
			# choose a direction in which to place a new room
			if randi_range(0, 1) == 0:
				dx = randi_range(-1, 1)
				dy = 0
			else:
				dx = 0
				dy = randi_range(-1, 1)

			if dx == 0 and dy == 0:
				continue
				
			# 30% - to generate adjacent to an existing room
			if randi_range(0, 100) > 70:
				current_room = room_pos_tiles[randi_range(0, len(room_pos_tiles) - 1)]

			# calc new room coord
			new_room = current_room + Vector4i(dx * room_size.x, dy * room_size.y, 0, Biome.Default)
			
			# ignore if it would overwrite a room
			var skip_attempt: bool = false
			for room in room_pos_tiles:
				if get_room_pos(new_room) == get_room_pos(room):
					skip_attempt = true
			if skip_attempt:
				continue

			break
			
		# register bridge room and introduce new partition
		if r >= minimum_rooms_before_bridge_count && randi_range(0, 100) > 100 - puzzle_gen_rate && !get_room_pos(current_room) in bridge_rooms_tiles:
			bridge_rooms_tiles.append(get_room_pos(current_room))
			new_room.z = get_room_partition(current_room) + 1
		else:
			new_room.z = get_room_partition(current_room)

		non_end_rooms.append(get_room_pos(current_room))

		# place the new room next
		paste_tile_region(get_room_pos(new_room), room_buf)
		room_pos_tiles.append(new_room)

		# add holes/ mazify
		if randi_range(0, 100) >= 100 - hole_gen_rate:
			gen_line_holes(get_room_pos(new_room))
			new_room.w = Biome.Hole
		elif randi_range(0, 100) >= 100 - maze_gen_rate:
			new_room.w = Biome.Maze

		# store to-be-placed doors
		if r <= rooms:
			# cur -> new, exit door + entry door
			if new_room.y < current_room.y:
				door_placement_buf.append([get_room_pos(current_room), Vector2.UP])
			elif new_room.y > current_room.y:
				door_placement_buf.append([get_room_pos(current_room), Vector2.DOWN])
			if new_room.x < current_room.x:
				door_placement_buf.append([get_room_pos(current_room), Vector2.LEFT])
			elif new_room.x > current_room.x:
				door_placement_buf.append([get_room_pos(current_room), Vector2.RIGHT])

		current_room = new_room

		# determine min & max for (mini)map offset
		min_coord.x = min(new_room.x, min_coord.x)
		min_coord.y = min(new_room.y, min_coord.y)

		max_coord.x = max(new_room.x, max_coord.x)
		max_coord.y = max(new_room.y, max_coord.y)
		
	
	room_pos_ends = room_pos_tiles.filter(func(el): return !get_room_pos(el) in non_end_rooms && get_room_pos(el) != get_room_pos(current_room))

	# convert min_coord to map coord
	min_coord /= room_size
	max_coord /= room_size

	# make a grid version of the map for further processing
	map_size = Vector2i(max_coord.x - min_coord.x + 1, max_coord.y - min_coord.y + 1)
	for col in map_size.y:
		map.append([])
		for row in map_size.x:
			map[col].resize(map_size.x)
			map[col].fill(null)

	for room in room_pos_tiles:
		var coord = get_room_pos(room)
		coord /= room_size
		coord -= min_coord

		if get_room_pos(room) in bridge_rooms_tiles:
			bridge_rooms.append(coord)
		
		map[coord.y][coord.x] = Vector4i(0, get_room_biome(room), -1, get_room_partition(room)) # pattern_id biome fused_room_id partition
		
	exit_room_coord = get_room_pos(current_room)
	

# is the given pattern found at the given position on the map?
func can_fuse(pos: Vector2i, pattern_id: int):
	var component_tile_parition: int = -1
	for comp in merge_patterns[pattern_id]:
		var room_pos = pos + Vector2i(comp.x, comp.y)
		if room_pos.y >= map_size.y || room_pos.x >= map_size.x:
			return false
		var tile = map[room_pos.y][room_pos.x]
		if tile == null || tile.x != 0 || (component_tile_parition != -1 && component_tile_parition != tile.w):
			return false
		component_tile_parition = tile.w
	return true

func fuse(pos: Vector2i, pattern_id: int, is_empty_room: bool = false):
	var fused_area_state_array: PackedByteArray
	var group_cam_limits: PackedVector2Array = [Vector2(INF, INF), Vector2(-1 * INF, -1 * INF)]
	var group_all_enemies_defeated: PackedByteArray

	fused_area_state_array.resize(merge_patterns[pattern_id].size())
	group_all_enemies_defeated.resize(merge_patterns[pattern_id].size())
	
	EnemySpawnArea.group_member_count = 0

	var is_room_with_puzzle: bool = merge_patterns[pattern_id].any(func(comp): return (pos + Vector2i(comp.x, comp.y)) in bridge_rooms)
	var is_locked_room = randi_range(0, 100) >= 100 - puzzle_is_lock_rate
	var is_room_with_to_many_puzzle: bool = !is_locked_room && merge_patterns[pattern_id].all(func(comp): return (pos + Vector2i(comp.x, comp.y)) in bridge_rooms)
	var is_challenge_room: bool = randi_range(0, 100) >= 100 - challenge_room_rate && !is_room_with_puzzle && Globals.current_level > 2 && !is_empty_room
	
	# find maze "seed"
	var maze_min: Vector2i = Vector2i.MAX
	var maze_max: Vector2i = Vector2i.MIN
	
	var should_gen_maze: bool = false
	
	var has_maze_seed: bool = merge_patterns[pattern_id].any(func(comp): return map[pos.y + int(comp.y)][pos.x + int(comp.x)] && map[pos.y + int(comp.y)][pos.x + int(comp.x)].y == Biome.Maze)
	var should_skip: bool = merge_patterns[pattern_id].any(func(comp): return map[pos.y + int(comp.y)][pos.x + int(comp.x)] && map[pos.y + int(comp.y)][pos.x + int(comp.x)].y == Biome.Hole)


	should_gen_maze = has_maze_seed && !should_skip
	should_gen_maze = should_gen_maze && pattern_id < merge_patterns.size() - 1

	if should_gen_maze && !is_empty_room:
		# expand maze "seed" to entire room
		for comp in merge_patterns[pattern_id]:
			var room_pos = pos + Vector2i(comp.x, comp.y)
			var room_tilemap_pos = (room_pos + min_coord) * room_size
		
			maze_min.x = min(maze_min.x, int(room_tilemap_pos.x))
			maze_min.y = min(maze_min.y, int(room_tilemap_pos.y))
			maze_max.x = max(maze_max.x, int(room_tilemap_pos.x + room_size.x))
			maze_max.y = max(maze_max.y, int(room_tilemap_pos.y + room_size.y))

		# generate maze
		gen_maze(maze_min + Vector2i.ONE * 2, maze_max - Vector2i.ONE * 2)
	
	for comp in merge_patterns[pattern_id]:
		var room_pos = pos + Vector2i(comp.x, comp.y)
		var tile = map[room_pos.y][room_pos.x]
				
		# fuse spawn areas by adding to the same group
		var spawn_enemies = !(room_pos + min_coord == Vector2i.ZERO) && !is_empty_room
		var is_puzzle_room = room_pos in bridge_rooms && !is_room_with_to_many_puzzle && !is_empty_room
		var is_count_puzzle_room = false
		
		var key = null
		if is_puzzle_room:
			var same_paritition_room_tiles = room_pos_tiles.filter(func(room): return get_room_partition(room) == tile.w && get_room_pos(room) != Vector2i.ZERO)
			var prev_paritition_room_tiles = room_pos_tiles.filter(func(room): return get_room_partition(room) < tile.w && get_room_pos(room) != Vector2i.ZERO)
			if is_locked_room:
				if prev_paritition_room_tiles.size() > 0:
					var random_partition_room = prev_paritition_room_tiles[randi_range(0, max(0,prev_paritition_room_tiles.size()-1))]
					key_rooms.append(random_partition_room)
				else:
					is_locked_room = false
			elif tile.w >= 1 && randi_range(0,100) > 25 && countables_count.size() == 0 && Globals.current_level > 10:
				for countable_type in [0,1,2,3]:
					var count = randi_range(0,9)
					
					for i in count:
						var random_partition_room = same_paritition_room_tiles[randi_range(0, max(0,same_paritition_room_tiles.size()-1))]
						countable_rooms.append(random_partition_room)
					
					countables_count.append(count)
				is_count_puzzle_room = true
				
		
				
		place_enemy_spawner({
			"room_pos": (room_pos + min_coord) * room_size,
			"group_state_array": fused_area_state_array,
		  	"group_cam_limits": group_cam_limits,
			"spawn_enemies": spawn_enemies,
		  	"group_all_enemies_defeated": group_all_enemies_defeated,
		  	"is_enemy_challenge_room": is_challenge_room,
			"is_puzzle_room": is_puzzle_room,
			"is_locked_room_puzzle": is_locked_room,
			"key": key,
			"is_count_puzzle_room": is_count_puzzle_room
			})
				
		if tile != null:
			map[room_pos.y][room_pos.x].x = pattern_id
			map[room_pos.y][room_pos.x].z = fused_rooms_count
			paste_tile_region((room_pos + min_coord) * room_size, walls_buf[comp.z])
				
	room_door_data.append([])
	fused_rooms_count += 1


func place_enemy_spawner(args: Dictionary):
	var room_center = $tilemap.map_to_local(args["room_pos"] + room_size / 2) / 2 - Vector2(355, 355) / 4
	var spawner = enemy_spawner.instantiate()
	
	if args["room_pos"] == Vector2i.ZERO:
		starting_room_spawner = spawner
	
	spawner.position = room_center
	spawner.group_id = fused_rooms_count
	
	spawner.group_shared_state = \
		{
		 "player_inside": args["group_state_array"],
		 "all_enemies_defeated": args["group_all_enemies_defeated"],
		 "cam_limits": args["group_cam_limits"],
		}
	
	spawner.spawned_enemies = !args["spawn_enemies"]
	spawner.is_enemy_challenge_room = args["is_enemy_challenge_room"]
	spawner.is_puzzle_room = args["is_puzzle_room"]
	spawner.is_locked_room_puzzle = args["is_locked_room_puzzle"]
	spawner.is_count_puzzle_room = args["is_count_puzzle_room"]
	spawner.key = args["key"]
	spawner.add_to_group(EnemySpawnArea.GROUP_PREFIX + str(fused_rooms_count))
	add_child(spawner)

func get_neighbours(tile: Vector2i) -> Array:
	return get_neighbours_direct(tile) + [$tilemap.get_cell_tile_data(tile + Vector2i.LEFT + Vector2i.DOWN), $tilemap.get_cell_tile_data(tile + Vector2i.RIGHT + Vector2i.DOWN), \
				$tilemap.get_cell_tile_data(tile + Vector2i.LEFT + Vector2i.UP), $tilemap.get_cell_tile_data(tile + Vector2i.RIGHT + Vector2i.UP)]

func get_neighbours_direct(tile: Vector2i) -> Array[TileData]:
	return [$tilemap.get_cell_tile_data(tile + Vector2i.LEFT), $tilemap.get_cell_tile_data(tile + Vector2i.RIGHT), \
				$tilemap.get_cell_tile_data(tile + Vector2i.UP), $tilemap.get_cell_tile_data(tile + Vector2i.DOWN)]


func get_neighbour_hole_count(neighbours: Array) -> int:
	var neighbouring_holes: int = 0

	for neighbour in neighbours:
		if neighbour && neighbour.get_custom_data("is_hole"):
			neighbouring_holes += 1
	
	return neighbouring_holes

func gen_maze(maze_min: Vector2i, maze_max: Vector2i):
	fill_tile_region(maze_min, maze_max - maze_min, Vector2i(0, 3), $tilemap)
	var maze_width: int = (maze_max.x - maze_min.x)
	var maze_height: int = (maze_max.y - maze_min.y)
	var maze_tile_count: int = maze_height * maze_width
	var neighbour_limit: int = 2

	var seen_tiles: PackedByteArray
	var maze: Array
	
	seen_tiles.resize(maze_tile_count)

	const neigbbour_positions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, \
			 Vector2i.DOWN + Vector2i.LEFT, Vector2i.RIGHT + Vector2i.DOWN, Vector2i.RIGHT, \
			  Vector2i.UP + Vector2i.LEFT, Vector2i.RIGHT + Vector2i.UP]

	var next_cell_pos: Vector2i = Vector2i(1, 1) + maze_min
	var iters = 0
	while iters < maze_tile_count * 0.8 && seen_tiles.count(1) < maze_tile_count:
		var neighbouring_holes: int
		var determined_next_cell = false

		while iters < maze_tile_count * 0.8 && !determined_next_cell:
			iters += 1

			var tried_up = false
			var tried_down = false
			var tried_left = false
			var tried_right = false

			# try next neighbour
			while !tried_up || !tried_down || !tried_left || !tried_right:
				var next_cell_candidate = next_cell_pos
				# choose direction
				var i_rnd = randi_range(0, 8)
				if i_rnd >= 6:
					next_cell_candidate += Vector2i.RIGHT
					tried_right = true
				elif i_rnd >= 4:
					next_cell_candidate += Vector2i.DOWN
					tried_down = true
				elif i_rnd >= 2:
					next_cell_candidate += Vector2i.LEFT
					tried_left = true
				else:
					next_cell_candidate += Vector2i.UP
					tried_up = true

				# check does the cell in that direction fullfill the criteria
				var next_cell = $tilemap.get_cell_tile_data(next_cell_candidate)
				neighbouring_holes = get_neighbour_hole_count(get_neighbours(next_cell_candidate))

				if next_cell && 8 - neighbouring_holes <= neighbour_limit && next_cell.get_custom_data("is_hole") && next_cell_candidate.x >= maze_min.x && next_cell_candidate.y >= maze_min.y && next_cell_candidate.x < maze_max.x && next_cell_candidate.y < maze_max.y:
					$tilemap.set_cell(next_cell_candidate, 0, Vector2i(2, 1))
					maze.push_back(next_cell_pos)
					next_cell_pos = next_cell_candidate
					determined_next_cell = true

			# non of the neighbours were good, track back to the previous cell
			neighbour_limit = 2
			if !determined_next_cell:
				var cell_candidate_pos = maze.pop_back()
				neighbour_limit = randi_range(2, 3)
				if cell_candidate_pos:
					next_cell_pos = Vector2i(cell_candidate_pos)

		var local_offset = next_cell_pos - maze_min
		seen_tiles[local_offset.x + local_offset.y * maze_width] = 1
		for neighbour_pos in neigbbour_positions:
			var neigbour_local_offset = (local_offset + neighbour_pos).x + (local_offset + neighbour_pos).y * maze_width
			if neigbour_local_offset >= 0 && neigbour_local_offset < seen_tiles.size():
				seen_tiles[neigbour_local_offset] = 1


# merge rooms and place walls and constructions
func gen_map_walls():
	for row in range(0, map_size.y):
		for col in range(0, map_size.x):
			if map[row][col] == null:
				continue
			var room_pos: Vector2i = Vector2i(col, row)
		
			for fuse_pattern_id in merge_patterns.size():
				if randi_range(0, 100) >= 100 - merge_rates[fuse_pattern_id] && can_fuse(room_pos, fuse_pattern_id):
					fuse(room_pos, fuse_pattern_id,  randi_range(0, 100) >= 90 && Globals.current_level >= 1)
				

# place doors if still needed
func gen_map_doors():
	const doorable_wall_tiles = [Vector2i(4, 0), Vector2i(5, 0), Vector2i(4, 1), Vector2i(5, 1)]

	var room_idx = 0
	for door_placement in door_placement_buf:
		var tilemap_pos = door_placement[0]

		# calc door position
		match door_placement[1]:
			Vector2.UP:
				tilemap_pos += Vector2i(floor(room_size.x / 2.0 - 1), 1)
			Vector2.DOWN:
				tilemap_pos += Vector2i(floor(room_size.x / 2.0 - 1), room_size.y - 2)
			Vector2.LEFT:
				tilemap_pos += Vector2i(1, floor(room_size.y / 2.0 - 1))
			Vector2.RIGHT:
				tilemap_pos += Vector2i(room_size.x - 2, floor(room_size.y / 2.0 - 1))

		# place door
		if $tilemap.get_cell_atlas_coords(tilemap_pos) in doorable_wall_tiles:
			place_door(tilemap_pos, door_placement[1], $tilemap)

		room_idx += 1
		
func gen_pots(illegal_tiles):
	for door_placement in door_placement_buf:
		var tilemap_pos = door_placement[0]
		var glob_pos = tilemap_to_global(tilemap_pos)
		if randi_range(0, 100) >= 100 - pot_gen_rate && glob_pos.distance_to($Player.global_position) > 500 && glob_pos.distance_to(exit_node.global_position) > 500:
			spawn_pots(tilemap_pos, illegal_tiles)

# given a polygon representing the room places an open rectangle of holes on the floor
func gen_line_holes(room_tilemap_position: Vector2i):
	var hole_rect: Array = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	hole_rect = hole_rect.map(func(el): return el * randi_range(3, 5) + Vector2(room_size) / 2)
	var room_rect: PackedVector2Array = [Vector2(randi_range(0, 4), randi_range(0, 4)), Vector2(room_size.x, 0), \
		 Vector2(room_size) - Vector2(randi_range(0, 2), randi_range(0, 2)), Vector2(0, room_size.y)]
	var intersection = Geometry2D.intersect_polygons(PackedVector2Array(hole_rect), room_rect)

	if intersection.is_empty():
		return
	intersection = intersection[0]

	for v0_idx in intersection.size():
		var v1_idx = (v0_idx + 1)%intersection.size()
		var v0 = Vector2i(intersection[v0_idx])
		var v1 = Vector2i(intersection[v1_idx])
		var e = (v0 - v1)

		# skip edges on the edge of the map
		if e.x == 0 || e.y == 0:
			continue

		var line = Geometry2D.bresenham_line(v0, v1)
		var keep_empty_tile_pos = line[clampi((line.size() - 2 + randi_range(0, 1)) / 2, 0, (line.size() - 1) / 2)]

		for tile_pos in line:
			if $tilemap.get_cell_atlas_coords(tile_pos + room_tilemap_position) == Vector2i(2, 1) && tile_pos != keep_empty_tile_pos:
				$tilemap.set_cell(
						tile_pos + room_tilemap_position,
						0,
						Vector2i(0, 3),
						0
					)
					
func spawn_pots(room_pos: Vector2i, illegal_tiles):
	for i in range(randi_range(3, max_pot_count)):
		var rel_pos = Vector2i.ZERO
		match randi_range(0, 3):
			0:
				rel_pos.x += randi_range(0, room_size.x - 5)
			1:
				rel_pos.y = room_size.y - 5
				rel_pos.x += randi_range(0, room_size.x - 5)
			2:
				rel_pos.y += randi_range(0, room_size.y - 5)
			3:
				rel_pos.y += randi_range(0, room_size.y - 5)
				rel_pos.x = room_size.x - 5

		var pot_map_position = room_pos + rel_pos + Vector2i(2, 2)

		if $tilemap.get_cell_atlas_coords(pot_map_position) == Vector2i(2, 1) && \
			$tilemap.get_cell_atlas_coords(pot_map_position + Vector2i.UP) == Vector2i(4, 0) || \
			$tilemap.get_cell_atlas_coords(pot_map_position + Vector2i.DOWN) == Vector2i(5, 0) || \
			$tilemap.get_cell_atlas_coords(pot_map_position + Vector2i.LEFT) == Vector2i(4, 1) || \
			$tilemap.get_cell_atlas_coords(pot_map_position + Vector2i.RIGHT) == Vector2i(5, 1):
			if $tilemap.get_cell_atlas_coords(global_to_tilemap(tilemap_to_global(pot_map_position))) == Vector2i(2, 1):
				if !pot_map_position in illegal_tiles:
					var p = pot.instantiate()
					p.global_position = tilemap_to_global(pot_map_position)
					add_child(p)
					move_child(p, 1)

func is_in_wall(glob_pos: Vector2) -> bool:
	var pos: Vector2i = global_to_tilemap(glob_pos)
	var tile_data = $tilemap.get_cell_tile_data(pos)
	return tile_data && tile_data.get_custom_data("is_wall")
	
func is_in_hole(glob_pos: Vector2) -> bool:
	var pos: Vector2i = global_to_tilemap(glob_pos)
	var tile_data = $tilemap.get_cell_tile_data(pos)
	return tile_data && tile_data.get_custom_data("is_hole")
	
func is_in_wall_or_hole(glob_pos: Vector2) -> bool:
	var pos: Vector2i = global_to_tilemap(glob_pos)
	var tile_data = $tilemap.get_cell_tile_data(pos)
	return tile_data && (tile_data.get_custom_data("is_hole") || tile_data.get_custom_data("is_wall"))
			
func find_twobytwo_space(glob_pos: Vector2) -> Vector2:
	var room = global_to_room(glob_pos)
	
	var twobytwo_space_candidates = []
	for x in room_size.x:
		for y in room_size.y:
			var room_tile_off = Vector2i(x, y)
			var tile_data0 = $tilemap.get_cell_tile_data(room + room_tile_off)
			var tile_data1 = $tilemap.get_cell_tile_data(room + room_tile_off + Vector2i.RIGHT)
			var tile_data2 = $tilemap.get_cell_tile_data(room + room_tile_off + Vector2i.DOWN)
			var tile_data3 = $tilemap.get_cell_tile_data(room + room_tile_off + Vector2i.DOWN + Vector2i.RIGHT)
			
			if tile_data0 && !tile_data0.get_custom_data("is_wall") && \
				tile_data1 && !tile_data1.get_custom_data("is_wall") && \
				tile_data2 && !tile_data2.get_custom_data("is_wall") && \
				tile_data3 && !tile_data3.get_custom_data("is_wall"):
				twobytwo_space_candidates.append(tilemap_to_global(room + room_tile_off))
	
	var return_pos = glob_pos
	if !twobytwo_space_candidates.is_empty():
		return_pos = twobytwo_space_candidates[randi_range(0, twobytwo_space_candidates.size() - 1)]
	return return_pos

func get_free_room_tiles(glob_pos) -> Array:
	var room_size: Vector2i = room_size - Vector2i(6,6)
	var room_center: Vector2i = global_to_tilemap(glob_pos)
		
	# how many free tiles?
	var free_tiles = []
	var prev_off = Vector2i.ZERO
	for x in room_size.x:
		for y in room_size.y:
			var tile_pos: Vector2i = room_center - room_size/2 + Vector2i(x,y)
			if !is_in_wall_or_hole(tilemap_to_global(tile_pos)) && abs(x - prev_off.x) + abs(y - prev_off.y) > 2:
				free_tiles.append(tile_pos)
				prev_off = Vector2i(x,y)
				
	return free_tiles

func spawn_shop():
	if !room_pos_ends.is_empty():
		var shop_pos = get_room_pos(room_pos_ends[randi_range(0, max(room_pos_ends.size() - 1, 0))])
		var room_center = tilemap_to_global(shop_pos + room_size/2)
		
		paste_tile_region(shop_pos, room_buf)
		fuse(global_to_room_on_map(room_center), merge_patterns.size()-randi_range(2,3), true)
		
		var s = shop.instantiate()
		s.position = room_center
		add_child(s)

func spawn_exit():
	# place exit and player
	if (Globals.current_level + 1) % Globals.exit_choice_step == 0 && (Globals.current_level + 1) != Globals.level_room_count.size():
		exit_node = exit.instantiate()
		exit_node.global_position = tilemap_to_global(exit_room_coord)
		exit_node.global_position += Vector2(7.5 * 355, 4.5 * 355 ) / 2.0 - Vector2(0, 355/2.0)
		
		var leave_node = exit.instantiate()
		leave_node.mode = Stairs.NextLevelMode.EXIT
		leave_node.global_position = exit_node.global_position - Vector2(355 + 355/2.0, -(355+ 355/2.0) ) / 2.0
		
		add_child(leave_node)
		move_child(leave_node, 1)
		
		var boss_node = exit.instantiate()
		boss_node.mode = Stairs.NextLevelMode.BOSS
		boss_node.global_position = exit_node.global_position - Vector2(-355 - 355/2.0, -(355+ 355/2.0)) / 2.0
		
		add_child(boss_node)
		move_child(boss_node, 1)
	else:
		exit_node = exit.instantiate()
		exit_node.global_position = tilemap_to_global(exit_room_coord)
		var original_pos = exit_node.global_position
		exit_node.global_position = find_twobytwo_space(exit_node.global_position)
		
		fill_tile_region(global_to_tilemap(exit_node.global_position), Vector2i(2, 2), Vector2i(2, 1))
		
		if exit_node.global_position != original_pos:
			exit_node.global_position += Vector2(355, 355) / 4.0
		else:
			exit_node.global_position += Vector2(7.5 * 355, 4.5 * 355) / 2.0
			
	add_child(exit_node)
	move_child(exit_node, 1)

func _ready() -> void:
	Globals.current_level_node = self
	Globals.level_node = self
	
	init_map_buffers()
	rooms = Globals.level_room_count[Globals.current_level]
	gen_map_layout()
	
	spawn_shop()
	
	if (Globals.current_level + 1) % Globals.exit_choice_step == 0 && (Globals.current_level + 1) != Globals.level_room_count.size():
		var room_center = tilemap_to_global(exit_room_coord + room_size/2)
		paste_tile_region(exit_room_coord, room_buf)
		fuse(global_to_room_on_map(room_center), merge_patterns.size()-3, true)
	
	gen_map_walls()
	spawn_exit()
	
	gen_map_doors()
		
	for key_room in key_rooms:
		var key = key_rsrc.instantiate()
		key.global_position = find_twobytwo_space(tilemap_to_global(get_room_pos(key_room)*1.0 + room_size/2.0))
		key.global_position += Vector2(355, 355) / 4.0
		add_child(key)
	
	$Player.global_position = find_twobytwo_space($Player.global_position)
	fill_tile_region(global_to_tilemap($Player.global_position), Vector2i(2, 2), Vector2i(2, 1))
	$Player.global_position += Vector2(355, 355) / 4.0
	$Player.room_respawn_point = $Player.global_position

	var illegal_tiles = []
	if countables_count.size() > 0:
		for countabel_id in [0,1,2,3]:
			for i in countables_count[countabel_id]:
				var countable_room = countable_rooms.pop_back()
				var free_room_tile = get_free_room_tiles(tilemap_to_global(get_room_pos(countable_room)*1.0 + room_size/2.0))
				
				var countable_inst = countable_rsrc.instantiate()
				countable_inst.countable_id = countabel_id
				
				var free_tile = free_room_tile[randi_range(0,max(free_room_tile.size()-1,0))]
				while free_tile in illegal_tiles:
					free_tile = free_room_tile[randi_range(0,max(free_room_tile.size()-1,0))]
					
				countable_inst.global_position = tilemap_to_global(free_tile)
				add_child(countable_inst)
				illegal_tiles.append(free_tile)

	gen_pots(illegal_tiles)
	
	Sounds.music.pitch_scale = 1.0


func _process(_delta: float) -> void:
	var shop_room = get_room_pos(room_pos_tiles[randi_range(1, len(room_pos_tiles) - 2)])
	
	if not spawned_mobs:
		if starting_room_spawner:
			starting_room_spawner._on_body_entered($Player)
		
		if Globals.minimap && Persistant.is_gacha_item_equipped(Gacha.GachaItems.Map):
			Globals.minimap.clear()
			Globals.minimap.draw_map(map)
			Globals.minimap.room_size = room_size
			Globals.minimap.min_coord = min_coord
		
		spawned_mobs = true
