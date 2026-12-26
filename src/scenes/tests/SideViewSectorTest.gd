extends Node2D

@onready var player: MC = $MC
@onready var hud: CanvasLayer = $HUD
@onready var camera: Camera2D = $Camera2D
@onready var pickup: Node2D = $WorldObjects/Pickups/Pickup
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
	if not ViewportLayout.play_area_changed.is_connected(_on_play_area_changed):
		ViewportLayout.play_area_changed.connect(_on_play_area_changed)
	
	_sync_play_area(ViewportLayout.get_play_rect())


func _on_play_area_changed(play_rect: Rect2) -> void:
	_sync_play_area(play_rect)


func _sync_play_area(play_rect: Rect2) -> void:
	if camera != null:
		camera.position = play_rect.get_center()
	if pickup != null:
		pickup.position = Vector2(play_rect.size.x * 0.66, play_rect.get_center().y)
