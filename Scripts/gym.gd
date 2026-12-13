extends Node2D

func _ready() -> void:
	var body = get_tree().get_first_node_in_group("Player")

	if body == null:
		print("Could not find Player in the Player group!")
		return

	var camera = body.get_node_or_null("Camera2D")

	if camera == null:
		print("Could not find Camera2D under Player!")
		return

	camera.make_current()
	body.equip_weapon()
