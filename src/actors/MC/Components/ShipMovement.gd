extends Node
class_name ShipMovement

var ship: Node2D = null
var horizontal_speed: float = 200.0
var vertical_speed: float = 300.0
var bounds: Rect2
var has_bounds: bool = false


func configure(target_ship: Node2D, new_horizontal_speed: float, new_vertical_speed: float) -> void:
	ship = target_ship
	horizontal_speed = new_horizontal_speed
	vertical_speed = new_vertical_speed


func set_speed(new_horizontal_speed: float, new_vertical_speed: float) -> void:
	horizontal_speed = new_horizontal_speed
	vertical_speed = new_vertical_speed


func set_bounds(new_bounds: Rect2) -> void:
	bounds = new_bounds
	has_bounds = true
	_clamp_to_bounds()


func read_input_direction() -> Vector2:
	return Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)


func move(direction: Vector2, delta: float) -> void:
	if ship == null:
		return
	ship.global_position.x += direction.x * horizontal_speed * delta
	ship.global_position.y += direction.y * vertical_speed * delta
	_clamp_to_bounds()


func _clamp_to_bounds() -> void:
	if ship == null or not has_bounds:
		return
	ship.global_position.x = clamp(ship.global_position.x, bounds.position.x, bounds.end.x)
	ship.global_position.y = clamp(ship.global_position.y, bounds.position.y, bounds.end.y)
