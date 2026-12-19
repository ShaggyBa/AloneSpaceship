extends BoxContainer

@export var detailed: bool = false

const BONUS_ITEMS: Array[Dictionary] = [
	{"type": &"passive_speed", "short": "СП", "full": "Скорость полета", "node": "Speed"},
	{"type": &"passive_damage", "short": "У", "full": "Урон", "node": "Damage"},
	{"type": &"passive_shoot_speed", "short": "СС", "full": "Скорость стрельбы", "node": "ShootSpeed"},
	{"type": &"passive_max_hp", "short": "З", "full": "Здоровье", "node": "Health"},
	{"type": &"passive_multiscore", "short": "МО", "full": "Множитель очков", "node": "Multiscore"},
]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not RunState.passive_bonus_counts_changed.is_connected(_on_passive_bonus_counts_changed):
		RunState.passive_bonus_counts_changed.connect(_on_passive_bonus_counts_changed)
	if not RunState.run_reset.is_connected(_on_run_reset):
		RunState.run_reset.connect(_on_run_reset)
	refresh()


func refresh() -> void:
	_apply_counts(RunState.get_passive_bonus_counts())


func _on_passive_bonus_counts_changed(counts: Dictionary) -> void:
	_apply_counts(counts)


func _on_run_reset() -> void:
	refresh()


func _apply_counts(counts: Dictionary) -> void:
	for item in BONUS_ITEMS:
		var label := get_node_or_null(str(item["node"])) as Label
		if label == null:
			continue
		var bonus_type: StringName = item["type"]
		var count := int(counts.get(bonus_type, 0))
		var title := str(item["full"] if detailed else item["short"])
		label.text = "%s:%d" % [title, count]
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
