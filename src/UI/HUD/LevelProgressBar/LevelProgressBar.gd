extends Control

@onready var bar: ProgressBar = $Bar


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bar != null:
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.show_percentage = false
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = 0.0


func set_progress(score: float, goal: float) -> void:
	if bar == null:
		return
	var ratio := 0.0
	if goal > 0.0:
		ratio = clampf(score / goal, 0.0, 1.0)
	bar.value = ratio * 100.0
