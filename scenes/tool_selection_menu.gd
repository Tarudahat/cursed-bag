extends Control

var tool_resources: Array[Resource]
@export var tools_resource_dir: String = "res://assets/UI/tools"

var tool_info_resources: Array[Resource]
@export var tools_info_resource_dir: String = "res://assets/UI/tools_info"

var selection_texture: Resource = preload("res://assets/UI/tool_select.png")
var tool_buttons: Dictionary = {}
var tool_display_nodes: Dictionary = {}

func _ready() -> void:
	# rushed job... I don't really enjoy this ngl
	
	# load in tool resources
	var rsrcs = ResourceLoader.list_directory(tools_resource_dir)
	rsrcs.sort()
	for res in rsrcs:
		if res.ends_with(".png"):
				tool_resources.append(load(tools_resource_dir + "/" + res))
				var tmp_img = tool_resources[tool_resources.size()-1].get_image()
				tmp_img.resize(128+32,128+32,Image.INTERPOLATE_BILINEAR)
				tool_resources[tool_resources.size()-1] = ImageTexture.create_from_image(tmp_img)
				
	var rsrcs2 = ResourceLoader.list_directory(tools_info_resource_dir)
	rsrcs2.sort()
	for res in rsrcs2:
		if res.ends_with(".png"):
				tool_info_resources.append(load(tools_info_resource_dir + "/" + res))
	
	var sorted_tool_list = Persistant.persistant_data["gacha_items"].duplicate(true)
	sorted_tool_list.sort()
	
	var active_tools = Persistant.persistant_data["active_tools"]
	
	for tool in sorted_tool_list:
		var texture_button = TextureButton.new()
		texture_button.toggle_mode = true
		texture_button.texture_normal = tool_resources[tool]
		
		var selector_overlay = TextureRect.new()
		selector_overlay.texture = selection_texture
		selector_overlay.scale = 0.63 * Vector2.ONE
		selector_overlay.visible = false
		
		$ScrollContainer/GridContainer.add_child(texture_button)
		texture_button.add_child(selector_overlay)
		texture_button.pressed.connect(handle_tool_press.bind(tool))
		texture_button.mouse_entered.connect(handle_tool_hover.bind(tool))
		
		tool_buttons[tool] = texture_button
	
		if tool in active_tools:
			display_equiped_tool(tool)
	
	$Label.text = str($HBoxContainer.get_child_count()) + "/3"

func handle_tool_hover(tool):
	Sounds.play_fwoot2(global_position+Vector2.UP*100)
	$TextureRect.texture = tool_info_resources[tool]
	$TextureRect2.texture = tool_resources[tool]

func handle_tool_press(tool):
	var active_tools = Persistant.persistant_data["active_tools"]

	if !tool in active_tools:
		if active_tools.count(-1) > 0:
			equip_tool(tool)
	else:
		unequip_tool(tool)
	
	$Label.text = str($HBoxContainer.get_child_count()) + "/3"
	
	Persistant.save_to_json(Persistant.game_save_location, Persistant.persistant_data)

func equip_tool(tool):
	var active_tools = Persistant.persistant_data["active_tools"]

	var tool_idx = active_tools.find(-1)
	active_tools[tool_idx] = tool
	display_equiped_tool(tool)
	
func display_equiped_tool(tool):
	var active_tools = Persistant.persistant_data["active_tools"]
	var tool_button = tool_buttons[tool]
	tool_button.get_child(0).visible = true
	
	var texture_rect = TextureRect.new()
	texture_rect.texture = tool_resources[tool]
	tool_display_nodes[tool] = texture_rect
	
	$HBoxContainer.add_child(texture_rect)
	
func unequip_tool(tool):
	var active_tools = Persistant.persistant_data["active_tools"]
	var tool_button = tool_buttons[tool]
	tool_button.get_child(0).visible = false
	
	var tool_idx = active_tools.find(tool)
	active_tools[tool_idx] = -1
	
	var to_rm_disp_node = tool_display_nodes[tool]
	if to_rm_disp_node:
		$HBoxContainer.remove_child(to_rm_disp_node)
		to_rm_disp_node.queue_free()
		tool_display_nodes[tool] = null
