class_name EnemyStats
extends Resource

@export_enum("Walker", "Blocker", "Ranged", "Flyer", "Charger")
var archetype: String = "Walker"


@export_group("Distances, in tiles")
@export var patrol_tiles: float = 5.0
@export var hover_tiles: float = 0.0
@export var aggro_range: float = 6.0
@export var attack_range: float = 1.5
@export var leash_range: float = 10.0

@export_group("Speed")
## 100 means the same speed as the player
@export_range(0.0, 200.0, 1.0) var move_speed_percent: float = 50.0

@export_group("Attack loop, in seconds")
@export var telegraph_duration: float = 0.40
@export var action_duration: float = 0.15
@export var recovery_duration: float = 0.65

@export_group("Durability")
@export var hits_to_kill: int = 1 
