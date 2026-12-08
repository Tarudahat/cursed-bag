extends Node2D

var orb = preload("res://entities/terrain/puzzles/puzzle_props/orb_button.tscn")

@export var orb_count: int = randi_range(4,6)

var orb_instances: Array
var puzzle_finished: bool = false

signal puzzle_failed
signal puzzle_succeeded

func _ready() -> void:
	if Globals.level_node:
		var free_tiles = Globals.level_node.get_free_room_tiles(global_position)

		# spawn orbs
		for orb_idx in orb_count:
			if !free_tiles.is_empty():
				var orb_instance = orb.instantiate()
				orb_instances.append(orb_instance)
				
				var tile_pos = free_tiles[randi_range(0,max(free_tiles.size()-1,0))]
				orb_instance.global_position = Globals.current_level_node.tilemap_to_global(tile_pos)
				free_tiles.erase(tile_pos)
					
				# connect got_hit 
				orb_instance.got_hit.connect(handle_hit.bind(orb_idx))
				orb_instance.inv_end.connect(func(): if !puzzle_finished: emit_signal("puzzle_failed"))
				get_parent().call_deferred("add_child", orb_instance)

func handle_hit(hp: int, orb_idx: int) -> void:
	orb_instances[orb_idx].glow(orb_count*0.75)
	Sounds.play_note(orb_idx)

	
	var all_orb_active = orb_instances.all(func(orb): return !orb.can_get_hit)
	if all_orb_active:
		puzzle_finished = true
		emit_signal("puzzle_succeeded")
