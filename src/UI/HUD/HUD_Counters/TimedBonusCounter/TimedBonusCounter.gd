extends CanvasItem

@onready var points_label := $Counter


func set_points(points: float) -> void:
	points_label.text = str(snapped(maxf(points, 0.0), 0.1)) + "с"


func get_points():
	return str(points_label.text)
