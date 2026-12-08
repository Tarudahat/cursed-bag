extends RigidBody2D

var other_texture = preload("res://assets/UI/g_ball02.png")

func _ready() -> void:
	if randi_range(0,100)>60:
		$Sprite2D.texture = other_texture
