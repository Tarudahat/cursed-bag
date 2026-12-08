extends CharEntity

var on_texture = preload("res://assets/tileset/switch_on.png")
var off_texture = null

func _ready() -> void:
	super()
	off_texture = $Sprite2D.texture

func glow(t: float = 1.0):
	$Sprite2D.texture = on_texture	
	dmg_timer.wait_time = t
	dmg_timer.start()
	can_get_hit = false

func _on_got_hit(hp: Variant) -> void:
	hp = 99999999

func _on_inv_end() -> void:
	$Sprite2D.texture = off_texture	
