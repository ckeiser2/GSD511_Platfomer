extends Area2D

@export_file("*.tscn") var next_level: String = ""

var nearby_player: Node2D = null
var is_loading: bool = false

@onready var prompt: Label = $prompt

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_loading or not is_instance_valid(nearby_player):
		return
	if Input.is_action_just_pressed("interact"):
		_load_next_level()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		nearby_player = body
		prompt.show()
func _on_body_exited(body: Node2D) -> void:
	if body == nearby_player:
		nearby_player = null
		prompt.hide()

func _load_next_level() -> void:
	if next_level.is_empty():
		push_warning("Choose a next level scene on this exit door.")
		return
	is_loading = true
	var error := get_tree().change_scene_to_file(next_level)
	if error != OK:
		is_loading = false
		push_warning("Could not load next level: " + next_level)
