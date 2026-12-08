extends Node2D

var shop_item_resource = preload("res://entities/misc/shop_item.tscn")

func _ready() -> void:
	if Globals.level_node:
		var free_tiles = Globals.level_node.get_free_room_tiles(global_position)

		# place down a few shop items at the free spots
		var shop_item_count = randi_range(3,5)
		if shop_item_count > free_tiles.size():
			shop_item_count = free_tiles.size()
		var shop_tiles = []
		
		while shop_tiles.size() < shop_item_count:
			var rnd_idx = randi_range(0, free_tiles.size() - 1)
			var rnd_tile = free_tiles[rnd_idx]
			if !rnd_tile in shop_tiles:
				shop_tiles.append(rnd_tile)
		
		var seen_items = []
		for shop_item_idx in shop_item_count:
			var shop_inst = shop_item_resource.instantiate()
			shop_inst.global_position = Globals.level_node.tilemap_to_global(shop_tiles[shop_item_idx])
			
			var item = randi_range(0, DungeonItems.Items.size()-1)
			while item in seen_items:
				item = randi_range(0, DungeonItems.Items.size()-1)
	
			seen_items.append(item)
			shop_inst.item = item as DungeonItems.Items
			
			get_parent().add_child(shop_inst)
