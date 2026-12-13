extends CharacterBody2D


const TILE_PX := 16.0

@export var stats: EnemyStats

var player: CharacterBody2D
var state_name := "calm"
var state_time := 0.0
var home := Vector2.ZERO
var facing := 1.0
var patrol_dir := 1.0
var hits_left := 1
var swung := false
var dash_left := 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	home = global_position
	player = get_tree().get_first_node_in_group("player")
	#if player == null:
	#	push_warning("Player could not be found through group")
	#	return
	if stats == null:
		push_warning("Assign an EnemyStats resource to %s" % name)
		return
		
	hits_left = stats.hits_to_kill
	if stats.leash_range <= stats.aggro_range:
		push_warning("Leash must stay larger than aggro on %s" % name)

func _physics_process(delta: float) -> void:
	if stats == null or player == null:
		return
	if not is_on_floor() and stats.archetype != "Flyer":
		velocity += get_gravity() * delta
		
	var dist := tiles_between(global_position, player.global_position)
	state_time += delta
	_advance_mode(dist)
	_move_for_job(delta)
	_check_attack_hit()
	move_and_slide()
	sprite.flip_h = facing < 0.0
	_paint()
	queue_redraw()

func _advance_mode(dist: float) -> void:
	if state_name == "telegraph" and state_time >= stats.telegraph_duration:
		_set_mode("action")
	elif state_name == "action" and state_time >= stats.action_duration:
		_set_mode("recovery")
	elif state_name == "recovery" and state_time >= stats.recovery_duration:
		if dist <= stats.aggro_range:
			_set_mode("chase")
		else:
			_set_mode("calm")
	elif state_name == "return":
		if global_position.distance_to(home) <= 4.0:
			_set_mode("calm")
	elif state_name == "calm" or state_name == "chase":
		if state_name == "chase" and dist > stats.leash_range:
			_set_mode("return")
		elif dist <= stats.attack_range:
			_set_mode("telegraph")
		elif dist <= stats.aggro_range:
			_set_mode("chase")
			
func _set_mode(next: String) -> void:
	if next == state_name:
		return
	state_name = next
	state_time = 0.0
	if next == "telegraph" and stats.archetype == "Charger":
		_face_player()
		dash_left = stats.attack_range * TILE_PX
	
	if next == "action":
		swung = false
		
func _move_for_job(delta: float) -> void:
	if stats.archetype == "Blocker":
		_move_blocker()
	elif stats.archetype == "Ranged":
		_face_player()
	elif stats.archetype == "Flyer":
		_move_flyer()
	elif stats.archetype == "Charger":
		_move_charger(delta)
	else:
		_move_walker()

func _move_walker() -> void:
	if state_name == "calm":
		var reach := stats.patrol_tiles * TILE_PX
		print("walker is calm")
		if global_position.x >= home.x + reach:
			patrol_dir = -1.0
		elif global_position.x <= home.x - reach:
			patrol_dir = 1.0
		facing = patrol_dir
		velocity.x = patrol_dir * _speed_px()
	elif state_name == "chase":
		_face_player()
		velocity.x = facing * _speed_px()
		print("walker is chasing player")
	elif state_name == "return":
		facing = signf(home.x - global_position.x)
		velocity.x = facing * _speed_px()
		print("walker is returning")
	else:
		velocity.x = 0.0
		
func _move_blocker() -> void:
	if state_name == "chase" or state_name == "return":
		_move_walker()
	else:
		velocity.x = 0.0
		
func _move_flyer() -> void:
	var hover_y := home.y - stats.hover_tiles * TILE_PX
	if state_name == "calm":
		var reach := stats.patrol_tiles * TILE_PX
		if global_position.x >= home.x + reach:
			patrol_dir = -1.0
		elif global_position.x <= home.x - reach:
			patrol_dir = 1.0
		facing = patrol_dir
		var lift := signf(hover_y - global_position.y) * 20.0
		velocity = Vector2(patrol_dir * _speed_px(), lift)
	elif state_name == "chase":
		var dir := player.global_position - global_position
		if dir.length() > 1.0:
			dir = dir.normalized()
		facing = signf(dir.x)
		velocity = dir * _speed_px()
	elif state_name == "return":
		var dir := home - global_position
		velocity = dir.normalized() * _speed_px()
	else: 
		velocity = Vector2.ZERO

func _move_charger(delta: float) -> void:
	if state_name == "action":
		var step := _speed_px() * delta
		if step > dash_left:
			step = dash_left
		velocity.x = facing * _speed_px()
		dash_left -= step
		if dash_left <= 0.0:
			velocity.x = 0.0
			_set_mode("recovery")
	else:
		velocity.x = 0.0

func _check_attack_hit() -> void:
	if state_name == "action" and not swung and stats.archetype != "Charger":
		swung = true
		if tiles_between(global_position, player.global_position) <= stats.attack_range:
			print("%s attack connected" % stats.archetype)
func stun() -> void:
	var from_front := signf(player.global_position.x - global_position.x) == signf(facing)
	if stats.archetype == "Blocker" and from_front and state_name != "recovery":
		print("Front armor held")
		return
	hits_left -= 1
	print("Hits left:", hits_left)
	if hits_left <= 0:
		queue_free()
		
func _face_player() -> void:
	facing = signf(player.global_position.x - global_position.x)
	if facing == 0.0:
		facing = 1.0

func _speed_px() -> float:
	return player.speed * stats.move_speed_percent / 100.0

func tiles_between(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b) / TILE_PX

func _paint() -> void:
	if state_name == "telegraph":
		sprite.modulate = Color(1.0, 0.45, 0.1)
	elif state_name == "action":
		sprite.modulate = Color(1.0, 0.2, 0.2)
	elif state_name == "recovery":
		sprite.modulate = Color(0.6, 0.75, 1.0)
	else:
		sprite.modulate = Color.WHITE
		
func _draw() -> void:
	if stats == null:
		return
	draw_arc(Vector2.ZERO, stats.aggro_range * TILE_PX, 0, TAU, 48, Color.YELLOW, 1.5)
	draw_arc(Vector2.ZERO, stats.attack_range * TILE_PX, 0, TAU, 48, Color.RED, 1.5)
	draw_arc(Vector2.ZERO, stats.leash_range * TILE_PX, 0, TAU, 64, Color.CYAN, 1.5)
