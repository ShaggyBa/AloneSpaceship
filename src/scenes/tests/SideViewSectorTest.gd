extends Node2D

@onready var player: MC = $MC
@onready var hud: CanvasLayer = $HUD
@onready var projectiles_container: Node2D = $WorldObjects/Projectiles


func _ready() -> void:
	RunState.reset_run()
	RunState.register_player(player)
	if player.weapon_controller != null:
		player.weapon_controller.set_projectile_parent(projectiles_container)
	if hud.has_method("bind_run_state"):
		hud.bind_run_state(RunState)
	if hud.has_method("bind_ship_stats"):
		hud.bind_ship_stats(player.get_ship_stats_node())
