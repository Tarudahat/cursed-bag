extends HBoxContainer

var tool_resources: Array[Resource]
@export var tools_resource_dir: String = "res://assets/UI/tools"
	
func _ready() -> void:
	if Persistant && !Persistant.persistant_data.is_empty():
		# rushed job... I don't really enjoy this ngl ^ SQUARED 
		
		# load in tool resources
		var rsrcs = ResourceLoader.list_directory(tools_resource_dir)
		rsrcs.sort()
		for res in rsrcs:
			if res.ends_with(".png"):
					tool_resources.append(load(tools_resource_dir + "/" + res))
					var tmp_img = tool_resources[tool_resources.size()-1].get_image()
					tmp_img.resize(128+32,128+32,Image.INTERPOLATE_BILINEAR)
					tool_resources[tool_resources.size()-1] = ImageTexture.create_from_image(tmp_img)
					
		
		var active_tools = Persistant.persistant_data["active_tools"]
		for tool in active_tools:
			if tool in Gacha.GachaItems.values():
				var texture_rect = TextureRect.new()
				texture_rect.texture = tool_resources[tool]
				add_child(texture_rect)
