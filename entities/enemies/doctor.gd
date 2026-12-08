extends CharEnemy
class_name Doctor

var syringe_sprite_rsrcs: Resource = preload("res://entities/ui/syringe_sprite.tscn")

var patients: Array[CharEnemy] = []
var main_patient: CharEnemy = null

var all_patients_healthy: bool = true
var healing_main_patient: bool = false
var can_heal: bool = true

var treatment_delay: float = 1.2
var sight_cooldown_delay: float = 2.0 
var wander_cooldown_delay: float = 3.0

func _ready() -> void:
	super()
	$WanderCooldownTimer.wait_time = wander_cooldown_delay + randf_range(-1,-1)
	speed = 180

func _physics_process(delta: float) -> void:
	# wander if all enemies in sight have full hp
	if all_patients_healthy || !can_heal:
		if global_position.distance_to(wander_target) > 100:
			velocity = global_position.direction_to(wander_target) * speed * speed_multiply 
		
	# walk towards main_patient
	elif main_patient && !healing_main_patient:
		velocity = global_position.direction_to(main_patient.global_position) * speed * speed_multiply * 1.5
	
	# stand still while prepping heal/ healing patient
	else:
		velocity = Vector2.ZERO
	
	char_entity_move_and_slide()

func get_main_patient() -> CharEnemy:
	var lowest_hp_percentage: float = INF
	var main_patient: CharEnemy = null
	
	for patient in patients:
		var hp_percentage: float = patient.hp / patient.max_hp
		if hp_percentage < lowest_hp_percentage && !patient.has_status_effect(StatusEffect.HEALING):
			lowest_hp_percentage = hp_percentage
			main_patient = patient

	all_patients_healthy = lowest_hp_percentage >= 1.0
	
	return main_patient

func _on_sight_area_body_entered(body: Node2D) -> void:
	if body is CharEntity:
		if !body is Doctor && body is CharEnemy:
			patients.append(body)
			main_patient = get_main_patient()

func _on_sight_area_body_exited(body: Node2D) -> void:
	if body is CharEnemy:
		patients.erase(body)

func _on_treatment_area_body_entered(body: Node2D) -> void:
	if body == main_patient:
		$TreatmentPrepTimer.wait_time = treatment_delay
		$TreatmentPrepTimer.start()
		healing_main_patient = true

func _on_treatment_area_body_exited(body: Node2D) -> void:
	if body == main_patient:
		$TreatmentPrepTimer.wait_time = treatment_delay
		$TreatmentPrepTimer.stop()
		healing_main_patient = false

func _on_treatment_prep_timer_timeout() -> void:
	if healing_main_patient && main_patient && can_heal:
		healing_main_patient = false
		var syringe_sprite_inst = syringe_sprite_rsrcs.instantiate()
		main_patient.apply_status_effect(StatusEffect.HEALING, 7.5 ,1)
		main_patient.add_child(syringe_sprite_inst)
		main_patient = get_main_patient()
		
		can_heal = false
		$SightCooldownTimer.wait_time = sight_cooldown_delay + randf_range(-1,1)
		$SightCooldownTimer.start()

func _on_sight_cooldown_timer_timeout() -> void:
	can_heal = true


func _on_wander_cooldown_timer_timeout() -> void:
	$WanderCooldownTimer.wait_time = wander_cooldown_delay + randf_range(-1,1)
	next_wander_target()


func _on_got_hit(_hp) -> void:
	$AnimatedSprite2D.material.set_shader_parameter("enabled", true)

func _on_inv_end() -> void:
	$AnimatedSprite2D.material.set_shader_parameter("enabled", false)
