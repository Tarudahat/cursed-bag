extends Node2D

var orb = preload("res://entities/terrain/puzzles/puzzle_props/orb_button.tscn")

@export var orb_count: int = randi_range(4,5)

var orb_instances: Array

var current_sequence_len: int = 2
var answer_sequence: Array

var input_sequence: Array
var playing_sequence_idx: int = 0
var playing_sequence: bool = false
var puzzle_finished: bool = false

signal puzzle_failed
signal puzzle_succeeded

func _ready() -> void:
	if Globals.level_node:
		var free_tiles = Globals.level_node.get_free_room_tiles(global_position)
		orb_count += round(Globals.current_level / 3.5)
		if orb_count > free_tiles.size():
			orb_count = free_tiles.size()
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
				get_parent().call_deferred("add_child", orb_instance)
		
		for seq_entry_idx in randi_range(4, max(orb_count - 1,5)):
			answer_sequence.append(randi_range(0, orb_count - 1))
			
		$Timer.start()
		$Timer2.start(answer_sequence.size()*1.7)


func handle_hit(hp: int, orb_idx: int) -> void:
	if !playing_sequence && !puzzle_finished:
		$Timer2.stop()
		input_sequence.append(orb_idx)
		orb_instances[orb_idx].glow()
		Sounds.play_note(orb_idx)
		
		# any mistakes so far?
		for seq_idx in input_sequence.size():
			if input_sequence[seq_idx] == answer_sequence[seq_idx]:
				if input_sequence.size() == current_sequence_len: # correctly did the stage
					current_sequence_len += 1
					
					if current_sequence_len >= answer_sequence.size():
						emit_signal("puzzle_succeeded")
						puzzle_finished = true
						playing_sequence = true
					else:
						playing_sequence_idx = 0
						$Timer.start()
						
					input_sequence = []
					break
			else:
				emit_signal("puzzle_failed")
				$Timer2.start(answer_sequence.size()*1.7)
				# reset seq, replay simon
				input_sequence = []
				playing_sequence_idx = 0
				$Timer.start()


func _on_timer_timeout() -> void:
	playing_sequence = true
	call_deferred("play_sequence")

func play_sequence():
	if playing_sequence_idx < current_sequence_len && !orb_instances.is_empty() && playing_sequence_idx < answer_sequence.size():
		orb_instances[answer_sequence[playing_sequence_idx]].glow()
		Sounds.play_note(answer_sequence[playing_sequence_idx])
		playing_sequence_idx += 1
		$Timer.start()
	else:
		playing_sequence = false

# player not interacting, keep repeating the pattern
func _on_timer_2_timeout() -> void:
	if !puzzle_finished:
		playing_sequence = true
		playing_sequence_idx = 0
		$Timer.start()
