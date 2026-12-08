extends Node

const game_save_location: String = "user://save_game.json"
const settings_save_location: String = "user://save_settings.json"

var persistant_data: Dictionary = {}
var settings: Dictionary = {}

var persistant_data_default: Dictionary = {	
	"gacha_skins": [0],
	"gacha_weapons": [0],
	"gacha_items": [],
	
	"gem_count": 0, # SET BACK
	"active_skin": 0,
	"active_weapon": 0, 
	"active_tools": [-1,-1,-1],
}

var settings_default: Dictionary = {
	"weapon_target_method": 0,
	"master_vol": 100,
	"music_vol": 100,
	"sfx_vol": 100,
}

func _ready() -> void:
	persistant_data = load_from_json(game_save_location)
	settings = load_from_json(settings_save_location)
	if persistant_data.is_empty():
		persistant_data = persistant_data_default.duplicate(true)
	if settings.is_empty():
		settings = settings_default.duplicate(true)
		
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), settings["master_vol"]/50.0)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), settings["music_vol"]/50.0)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Sfx"), settings["sfx_vol"]/50.0)
	

func is_gacha_item_equipped(item: Gacha.GachaItems) -> bool:
	return (item as int) in Persistant.persistant_data["active_tools"]

func clear_save():
	DirAccess.remove_absolute(game_save_location)
	DirAccess.remove_absolute(settings_save_location)

func save_to_json(file_location: String, dict: Dictionary):
	var file = FileAccess.open(file_location, FileAccess.WRITE)
	var json_str = JSON.stringify(dict)
	file.store_line(json_str)
	
func load_from_json(file_location: String) -> Dictionary:
	var file = FileAccess.open(file_location, FileAccess.READ)
	if file:
		var json_str = file.get_line()
		var parsed_data = JSON.parse_string(json_str)
		if parsed_data:
			for key in parsed_data:
				if parsed_data[key] is float:
					parsed_data[key] = parsed_data[key] as int
				elif parsed_data[key] is Array:
					var array: Array[int] = []
					for val in parsed_data[key]:
						array.append(val as int)
					parsed_data[key] = array
				
			return parsed_data
	return {}
