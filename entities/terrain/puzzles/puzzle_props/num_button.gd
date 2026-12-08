extends CharEntity

@export var value = 0
@export var value_cap = 9

@export var countable_id = 0

func _ready() -> void:
	super()
	$Label.text = str(value)
	if $Countables.get_child(countable_id):
		$Countables.get_child(countable_id).visible = true

func next_num():
	value += 1
	value %= (value_cap + 1)
	$Label.text = str(value)
