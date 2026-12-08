extends Area2D
class_name Stairs

enum NextLevelMode {NEXT_LVL, BOSS, EXIT}
@export var mode: NextLevelMode = NextLevelMode.NEXT_LVL

var target_scene
var leave = false

func _ready() -> void:
	if Globals.current_level >= len(Globals.level_room_count)-1 && mode == NextLevelMode.NEXT_LVL:
		mode = NextLevelMode.EXIT
	$signs.get_child(mode).visible = true

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if is_node_ready():
			Globals.player_ui.get_node("AnimationPlayer").play("fade_out")
			get_tree().paused = true
			$Timer.start()


func _on_timer_timeout() -> void:
	match mode:
		NextLevelMode.NEXT_LVL:
			Globals.next_level()
		NextLevelMode.EXIT:
			Globals.win_screen()
		NextLevelMode.BOSS:
			Globals.boss_level()
