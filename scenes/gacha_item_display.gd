extends TextureRect

var gacha_type: Gacha.GachaType =  Gacha.GachaType.Weapon
var gacha_id: int = 0

const char_rsrc_dir: String = "res://assets/UI/carousel_01"
const weapon_rsrc_dir: String = "res://assets/UI/carousel_02"
const tool_rsrc_dir: String = "res://assets/UI/tools"
var rsrcs_dict: Array = [[],[],[]]

func _ready() -> void:
	# this code is a disgrace
	var dirs = [weapon_rsrc_dir, char_rsrc_dir, tool_rsrc_dir]
	for idx in 3:
		var dir = dirs[idx]
		var rsrcs = ResourceLoader.list_directory(dir)
		rsrcs.sort()
		for res in rsrcs:
			if res.ends_with(".png") && !res.contains("locked"):
					rsrcs_dict[idx].append(load(dir + "/" + res))

var display_set = false
func set_display(gacha_type: Gacha.GachaType, id: int):
	texture = rsrcs_dict[gacha_type][id]
	display_set = true

func _process(delta: float) -> void:
	if display_set && Input.is_action_just_pressed("hit_btn") || Input.is_action_just_pressed("ui_accept"):
		get_parent().get_parent().get_node("AnimationPlayer").play("RESET")

enum GachaWeapons {SwordAndShield, GachaSpear, Gun}#, Hammer, Gun, Bomb} # 6.25%
enum GachaSkins {Hero, Girl, Anime}#, Girl, Eye, Skull} # 12.25%
enum GachaItems {Inventory_I, Inventory_II, Magnet, ProfHat, HPBonus, EasyMode, RunningShoes, ExtraLife, Feature, Map}#, ChronosPocketwatch, , , , HardMode, } # 81.5%
