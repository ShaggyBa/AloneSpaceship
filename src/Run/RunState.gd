extends Node

signal score_changed(score: float)
signal multiscore_changed(multiscore: float)
signal player_registered(player: Node)
signal run_ended(reason: StringName)
signal run_reset

var score: float = 0.0
var multiscore: float = 1.0
var resources: Dictionary = {}
var upgrades: Array = []
var player: Node = null
var player_stats: Node = null
var current_goal = null
var is_run_ended: bool = false
var end_reason: StringName = &""


func reset_run() -> void:
	score = 0.0
	multiscore = 1.0
	resources.clear()
	upgrades.clear()
	current_goal = null
	is_run_ended = false
	end_reason = &""
	_mirror_main()
	score_changed.emit(score)
	multiscore_changed.emit(multiscore)
	GameEvents.emit_score_changed(score)
	GameEvents.emit_multiscore_changed(multiscore)
	run_reset.emit()


func add_score(amount: float) -> void:
	set_score(score + amount)


func set_score(value: float) -> void:
	score = max(value, 0.0)
	_mirror_main()
	score_changed.emit(score)
	GameEvents.emit_score_changed(score)


func set_multiscore(value: float) -> void:
	multiscore = max(value, 0.0)
	multiscore_changed.emit(multiscore)
	GameEvents.emit_multiscore_changed(multiscore)


func register_player(new_player: Node) -> void:
	player = new_player
	player_stats = null
	if player != null and player.has_method("get_ship_stats_node"):
		player_stats = player.get_ship_stats_node()
	_mirror_main()
	player_registered.emit(player)


func register_player_stats(stats: Node) -> void:
	player_stats = stats


func end_run(reason: StringName = &"completed") -> void:
	if is_run_ended:
		return
	is_run_ended = true
	end_reason = reason
	run_ended.emit(reason)


func get_player_position(default_position: Vector2 = Vector2.ZERO) -> Vector2:
	if player is Node2D:
		return player.global_position
	return default_position


func get_player_damage(default_damage: float = 1.0) -> float:
	if player_stats != null and player_stats.has_method("get_snapshot"):
		return float(player_stats.get_snapshot().get("damage", default_damage))
	if player != null:
		var value = player.get("mcDamage")
		if value != null:
			return float(value)
	return default_damage


func get_player_max_hp(default_hp: float = 1.0) -> float:
	if player_stats != null and player_stats.has_method("get_snapshot"):
		return float(player_stats.get_snapshot().get("max_hp", default_hp))
	if player != null:
		var value = player.get("maxHP")
		if value != null:
			return float(value)
	return default_hp


func get_player_shoot_delay(default_delay: float = 1.0) -> float:
	if player_stats != null and player_stats.has_method("get_snapshot"):
		return float(player_stats.get_snapshot().get("shoot_delay", default_delay))
	if player != null:
		var value = player.get("mcShootSpeed")
		if value != null:
			return float(value)
	return default_delay


func is_player_dead() -> bool:
	if player == null:
		return false
	var value = player.get("isDead")
	return bool(value) if value != null else false


func _mirror_main() -> void:
	var main := get_node_or_null("/root/Main")
	if main == null:
		return
	main.points = int(score)
	main.MC = player
