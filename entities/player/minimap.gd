extends TileMapLayer

var room_size := Vector2i(16, 10)
var min_coord := Vector2i.MAX

func draw_map(map):
	clear()
	for x in map[0].size():
		for y in map.size():
			set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

func draw_pin(global_pos: Vector2):
	if Globals.level_node:
		var coord = Globals.level_node.global_to_tilemap(global_pos) * 1.0 / (room_size * 1.0) - min_coord * 1.0
		set_cell(Vector2i(coord.x, coord.y), 0, Vector2i(1, 0))
		
func clear_pin(global_pos: Vector2):
	if Globals.level_node:
		var coord = Globals.level_node.global_to_tilemap(global_pos) * 1.0 / (room_size * 1.0) - min_coord * 1.0
		set_cell(Vector2i(coord.x, coord.y), 0, Vector2i(0, 1))
		
