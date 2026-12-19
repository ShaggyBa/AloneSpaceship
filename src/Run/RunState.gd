extends Node

signal score_changed(score: float)
signal multiscore_changed(multiscore: float)
signal player_registered(player: Node)
signal run_ended(reason: StringName)
signal run_reset
signal passive_bonus_counts_changed(counts: Dictionary)

const PASSIVE_BONUS_TYPES: Array[StringName] = [
	&"passive_speed",
	&"passive_damage",
	&"passive_shoot_speed",
	&"passive_max_hp",
	&"passive_multiscore",
]

var score: float = 0.0
var multiscore: float = 1.0
var resources: Dictionary = {}
var upgrades: Array = []
var player: Node = null
var player_stats: Node = null
var current_goal = null
var is_run_ended: bool = false
var end_reason: StringName = &""
var passive_bonus_counts: Dictionary = {}


func _ready() -> void:
	_reset_passive_bonus_counts()
	if not GameEvents.bonus_applied.is_connected(_on_bonus_applied):
		GameEvents.bonus_applied.connect(_on_bonus_applied)


func reset_run() -> void:
	score = 0.0
	multiscore = 1.0
	resources.clear()
	upgrades.clear()
	current_goal = null
	is_run_ended = false
	end_reason = &""
	_reset_passive_bonus_counts()
	_mirror_main()
	score_changed.emit(score)
	multiscore_changed.emit(multiscore)
	GameEvents.emit_score_changed(score)
	GameEvents.emit_multiscore_changed(multiscore)
	passive_bonus_counts_changed.emit(get_passive_bonus_counts())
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


func get_passive_bonus_counts() -> Dictionary:
	return passive_bonus_counts.duplicate()


func get_passive_bonus_count(bonus_type: StringName) -> int:
	return int(passive_bonus_counts.get(bonus_type, 0))


func _reset_passive_bonus_counts() -> void:
	passive_bonus_counts.clear()
	for bonus_type in PASSIVE_BONUS_TYPES:
		passive_bonus_counts[bonus_type] = 0


func _on_bonus_applied(bonus_type: StringName, _source: Node) -> void:
	if bonus_type not in PASSIVE_BONUS_TYPES:
		return
	passive_bonus_counts[bonus_type] = get_passive_bonus_count(bonus_type) + 1
	passive_bonus_counts_changed.emit(get_passive_bonus_counts())


func _mirror_main() -> void:
	var main := get_node_or_null("/root/Main")
	if main == null:
		return
	main.points = int(score)
	main.MC = player
