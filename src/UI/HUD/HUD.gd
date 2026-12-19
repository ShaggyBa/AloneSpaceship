extends CanvasLayer


@onready var current_scene = get_parent()
@onready var mc_instance = current_scene.get_node_or_null("MC")

var run_state: Node = null
var ship_stats: Node = null
var start_mc_Speed: float = 1.0
var mc_start_shoot_delay: float = 1.0


@onready var score_counter = $HUD/HBoxContainer/VBoxContainer/ScoreCounter
@onready var health_counter = $HUD/HBoxContainer/VBoxContainer/HealthCounter

@onready var damage_counter = $HUD/PauseMenu/CenterContainer2/HUD/StatsRow/DamageCounter
@onready var speed_counter = $HUD/PauseMenu/CenterContainer2/HUD/StatsRow/SpeedCounter
@onready var shoot_speed_counter = $HUD/PauseMenu/CenterContainer2/HUD/StatsRow/ShootSpeedCounter
@onready var multiscore_counter = $HUD/PauseMenu/CenterContainer2/HUD/StatsRow/MultiscoreCounter
@onready var shield_counter = $HUD/PauseMenu/CenterContainer2/HUD/ActiveRow/ShieldCounter
@onready var damage_boost_counter = $HUD/PauseMenu/CenterContainer2/HUD/ActiveRow/DamageBoostCounter
@onready var active_bonus_row = $HUD/PauseMenu/CenterContainer2/HUD/ActiveRow
@onready var level_progress_bar = $HUD/LevelProgressBar


var current_mc_hp
var current_mc_speed
var current_mc_shoot_speed
var current_mc_damage
var current_score

func _ready() -> void:
	bind_run_state(RunState)
	if mc_instance != null:
		start_mc_Speed = max((mc_instance.mcSpeed + mc_instance.mcVSpeed) / 2.0, 0.01)
		mc_start_shoot_delay = max(mc_instance.mcShootSpeed, 0.01)
	if RunState.player_stats != null:
		bind_ship_stats(RunState.player_stats)
	elif mc_instance != null:
		if mc_instance.has_method("get_ship_stats_node"):
			var stats_node: Node = mc_instance.get_ship_stats_node() as Node
			if stats_node != null:
				bind_ship_stats(stats_node)
		if ship_stats == null and mc_instance.has_signal("stats_changed"):
			mc_instance.stats_changed.connect(_on_ship_stats_changed)
	get_stats()
	set_stats()
	if current_scene.has_signal("score_changed"):
		current_scene.score_changed.connect(_on_score_changed)
	if not RunState.multiscore_changed.is_connected(_on_multiscore_changed):
		RunState.multiscore_changed.connect(_on_multiscore_changed)
	_on_multiscore_changed(RunState.multiscore)
	_refresh_active_bonus_counters()
	_refresh_level_progress(RunState.score)
	

func _process(_delta: float) -> void:
	if run_state == null and not current_scene.has_signal("score_changed"):
		current_score = current_scene.points
		score_counter.set_points(int(current_score))

	if ship_stats != null:
		return

	if mc_instance != null and \
	(current_mc_hp != mc_instance.mcHP or \
	 current_mc_speed != snapped((mc_instance.mcSpeed + mc_instance.mcVSpeed) / 2 / start_mc_Speed, 0.01) or \
	 current_mc_shoot_speed != snapped(mc_start_shoot_delay / mc_instance.mcShootSpeed, 0.01) or \
	 current_mc_damage != mc_instance.mcDamage):
		
		get_stats()
		set_stats()


func get_stats():
	if ship_stats != null and ship_stats.has_method("get_snapshot"):
		_apply_stats_snapshot(ship_stats.get_snapshot())
		return
	if mc_instance == null:
		current_mc_hp = 0
		current_mc_speed = 0
		current_mc_shoot_speed = 0
		current_mc_damage = 0
		return
	current_mc_hp = mc_instance.mcHP
	current_mc_speed = snapped((mc_instance.mcSpeed + mc_instance.mcVSpeed) / 2 / start_mc_Speed, 0.01)
	current_mc_shoot_speed = snapped(mc_start_shoot_delay / mc_instance.mcShootSpeed, 0.01)
	current_mc_damage = mc_instance.mcDamage
	
func set_stats():
	if health_counter == null or damage_counter == null or speed_counter == null or shoot_speed_counter == null:
		return
	health_counter.set_points(current_mc_hp)
	damage_counter.set_points(current_mc_damage)
	speed_counter.set_points(current_mc_speed)
	shoot_speed_counter.set_points(current_mc_shoot_speed)
	_refresh_active_bonus_counters()


func refresh_pause_stats() -> void:
	if not is_node_ready():
		return
	get_stats()
	set_stats()
	_on_multiscore_changed(RunState.multiscore)
	_refresh_active_bonus_counters()


func _on_multiscore_changed(multiscore: float) -> void:
	if multiscore_counter != null:
		multiscore_counter.set_points(multiscore)


func _refresh_active_bonus_counters() -> void:
	_update_timed_counter(shield_counter, mc_instance, "isInvicibility", "timerDuringShieldBonus")
	_update_timed_counter(damage_boost_counter, mc_instance, "isDamageUp", "timerDuringDamageBonus")
	if active_bonus_row != null:
		active_bonus_row.visible = (shield_counter != null and shield_counter.visible) or (damage_boost_counter != null and damage_boost_counter.visible)


func _update_timed_counter(counter: CanvasItem, player: Node, active_property: String, timer_property: String) -> void:
	if counter == null:
		return
	if player == null or bool(player.get("isDead")) or not bool(player.get(active_property)):
		counter.visible = false
		return
	var timer := player.get(timer_property) as Timer
	if timer == null or timer.is_stopped():
		counter.visible = false
		return
	counter.visible = true
	if counter.has_method("set_points"):
		counter.set_points(timer.time_left)


func _on_score_changed(score: float) -> void:
	current_score = score
	score_counter.set_points(int(current_score))
	_refresh_level_progress(score)


func _refresh_level_progress(score: float) -> void:
	if level_progress_bar == null or not level_progress_bar.has_method("set_progress"):
		return
	var goal := 100000.0
	if current_scene != null:
		var scene_goal = current_scene.get("pointsToSpawnBoss")
		if scene_goal != null:
			goal = float(scene_goal)
	level_progress_bar.set_progress(score, goal)


func _on_ship_stats_changed(stats: Dictionary) -> void:
	_apply_stats_snapshot(stats)
	set_stats()


func bind_run_state(new_run_state: Node) -> void:
	if run_state != null and run_state.score_changed.is_connected(_on_score_changed):
		run_state.score_changed.disconnect(_on_score_changed)
	if run_state != null and run_state.player_registered.is_connected(_on_player_registered):
		run_state.player_registered.disconnect(_on_player_registered)
	run_state = new_run_state
	if run_state == null:
		return
	if not run_state.score_changed.is_connected(_on_score_changed):
		run_state.score_changed.connect(_on_score_changed)
	if not run_state.player_registered.is_connected(_on_player_registered):
		run_state.player_registered.connect(_on_player_registered)
	_on_score_changed(run_state.score)


func bind_ship_stats(new_ship_stats: Node) -> void:
	if ship_stats != null and ship_stats.stats_changed.is_connected(_on_ship_stats_changed):
		ship_stats.stats_changed.disconnect(_on_ship_stats_changed)
	ship_stats = new_ship_stats
	if ship_stats == null:
		return
	if not ship_stats.stats_changed.is_connected(_on_ship_stats_changed):
		ship_stats.stats_changed.connect(_on_ship_stats_changed)
	_apply_stats_snapshot(ship_stats.get_snapshot())
	set_stats()


func _apply_stats_snapshot(stats: Dictionary) -> void:
	current_mc_hp = int(stats.get("hp", 0))
	current_mc_speed = snapped(float(stats.get("speed", 0.0)) / start_mc_Speed, 0.01)
	current_mc_shoot_speed = snapped(mc_start_shoot_delay / max(float(stats.get("shoot_delay", mc_start_shoot_delay)), 0.01), 0.01)
	current_mc_damage = int(stats.get("damage", 0))


func _on_player_registered(player: Node) -> void:
	mc_instance = player
	if mc_instance == null:
		return
	start_mc_Speed = max((mc_instance.mcSpeed + mc_instance.mcVSpeed) / 2.0, 0.01)
	mc_start_shoot_delay = max(mc_instance.mcShootSpeed, 0.01)
	if mc_instance.has_method("get_ship_stats_node"):
		var stats_node: Node = mc_instance.get_ship_stats_node() as Node
		if stats_node != null:
			bind_ship_stats(stats_node)
