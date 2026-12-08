extends Node2D

var num_orb = preload("res://entities/terrain/puzzles/puzzle_props/num_button.tscn")

@export var orb_count: int = randi_range(1,4)

var orb_instances: Array
var puzzle_finished: bool = false

signal puzzle_succeeded
signal puzzle_failed

	#place 2 - 4 counter buttons
	# if each has count equal what was placed in level succeed

func _ready() -> void:
	var countable_ids = [0,1,2,3]
	if Globals.current_level_node:
		var free_tiles =  Globals.current_level_node.get_free_room_tiles(global_position)
		
		for orb_idx in 4:
			if !free_tiles.is_empty():
				var orb_instance = num_orb.instantiate()
				orb_instances.append(orb_instance)
				
				var countable_id = countable_ids[randi_range(0,max(countable_ids.size()-1,0))]
				orb_instance.countable_id = countable_id
				countable_ids.erase(countable_id)
				
				var tile_pos = free_tiles[randi_range(0,max(free_tiles.size()-1,0))]
				orb_instance.global_position = Globals.current_level_node.tilemap_to_global(tile_pos)
				free_tiles.erase(tile_pos)
							
				# connect got_hit 
				orb_instance.got_hit.connect(handle_hit.bind(orb_idx))
				get_parent().call_deferred("add_child", orb_instance)
				

	
func handle_hit(hp: int, orb_idx: int) -> void:
	var hit_orb = orb_instances[orb_idx]
	hit_orb.next_num()
	if !puzzle_finished && Globals.current_level_node:
		if Globals.current_level_node.countables_count.is_empty():
			emit_signal("puzzle_succeeded")
			puzzle_finished = true
		else:
			var puzzle_succeeded = true
			for orb in orb_instances:
				puzzle_succeeded = puzzle_succeeded && (orb.value == Globals.current_level_node.countables_count[orb.countable_id])
			if puzzle_succeeded:
				emit_signal("puzzle_succeeded")
				puzzle_finished = true	
