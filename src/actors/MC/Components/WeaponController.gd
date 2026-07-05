extends Node
class_name WeaponController

signal shot_created(projectile: Node)

var owner_ship: Node2D = null
var muzzle: Node2D = null
var stats: ShipStats = null
var normal_projectile_scene: PackedScene = null
var bonus_projectile_scene: PackedScene = null
var shot_sound: AudioStreamPlayer = null
var projectile_parent: Node = null
var direction: Vector2 = Vector2.RIGHT
var normal_timer := Timer.new()
var bonus_timer := Timer.new()


func _ready() -> void:
	normal_timer.one_shot = true
	bonus_timer.one_shot = true
	add_child(normal_timer)
	add_child(bonus_timer)


func configure(
	target_owner: Node2D,
	target_muzzle: Node2D,
	target_stats: ShipStats,
	normal_scene: PackedScene,
	bonus_scene: PackedScene,
	audio_player: AudioStreamPlayer
) -> void:
	owner_ship = target_owner
	muzzle = target_muzzle
	stats = target_stats
	normal_projectile_scene = normal_scene
	bonus_projectile_scene = bonus_scene
	shot_sound = audio_player
	update_fire_rate()


func set_stats(new_stats: ShipStats) -> void:
	stats = new_stats
	update_fire_rate()


func set_direction(new_direction: Vector2) -> void:
	if new_direction == Vector2.ZERO:
		return
	direction = new_direction.normalized()


func set_projectile_parent(parent: Node) -> void:
	projectile_parent = parent


func update_fire_rate() -> void:
	var delay := 0.5
	if stats != null:
		delay = stats.get_shoot_delay()
	normal_timer.wait_time = delay
	bonus_timer.wait_time = delay


func stop_timers() -> void:
	normal_timer.stop()
	bonus_timer.stop()


func try_shoot(use_bonus_projectile: bool = false, projectile_scale: Vector2 = Vector2.ONE) -> Node:
	if use_bonus_projectile:
		if not bonus_timer.is_stopped() or not normal_timer.is_stopped():
			return null
		bonus_timer.start()
	else:
		if not normal_timer.is_stopped() or not bonus_timer.is_stopped():
			return null
		normal_timer.start()
	return fire(use_bonus_projectile, projectile_scale)


func fire(use_bonus_projectile: bool = false, projectile_scale: Vector2 = Vector2.ONE) -> Node:
	if muzzle == null:
		return null
	var scene := bonus_projectile_scene if use_bonus_projectile else normal_projectile_scene
	if scene == null:
		return null
	var projectile := scene.instantiate()
	var damage := 1.0
	if stats != null:
		damage = float(stats.get_damage())
	if use_bonus_projectile:
		damage /= 1.5
	projectile.set("damage", damage)
	projectile.set("direction", direction)
	if not use_bonus_projectile:
		projectile.scale = projectile_scale
	SpawnService.spawn_at(projectile, muzzle.global_position, projectile_parent)
	if shot_sound != null:
		shot_sound.play()
	shot_created.emit(projectile)
	return projectile
