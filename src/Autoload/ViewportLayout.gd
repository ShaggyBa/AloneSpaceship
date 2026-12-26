extends Node

signal play_area_changed(play_rect: Rect2)

const DESIGN_SIZE := Vector2(1152.0, 648.0)

const MIN_WINDOW_SIZE := Vector2i(960, 540)

const PLAYER_MARGIN_LEFT := 100.0
const PLAYER_MARGIN_TOP := 50.0
const PLAYER_MARGIN_RIGHT := 50.0
const PLAYER_MARGIN_BOTTOM := 50.0

const DEFAULT_SPAWN_MARGIN_X := 48.0


func _ready() -> void:
	var window := get_window()

	if window != null:
		window.min_size = MIN_WINDOW_SIZE
		window.unresizable = false

	var viewport := get_viewport()

	if viewport != null and not viewport.size_changed.is_connected(_on_viewport_size_changed):
		viewport.size_changed.connect(_on_viewport_size_changed)

	_on_viewport_size_changed()


func get_play_rect() -> Rect2:
	var viewport := get_viewport()

	if viewport == null:
		return Rect2(Vector2.ZERO, DESIGN_SIZE)

	return viewport.get_visible_rect()


func get_play_size() -> Vector2:
	return get_play_rect().size


func get_camera_center() -> Vector2:
	return get_play_rect().get_center()


func get_player_bounds() -> Rect2:
	var play_rect := get_play_rect()
	var origin := play_rect.position + Vector2(PLAYER_MARGIN_LEFT, PLAYER_MARGIN_TOP)
	var bounds_size := play_rect.size - Vector2(
		PLAYER_MARGIN_LEFT + PLAYER_MARGIN_RIGHT,
		PLAYER_MARGIN_TOP + PLAYER_MARGIN_BOTTOM
	)
	bounds_size.x = maxf(bounds_size.x, 1.0)
	bounds_size.y = maxf(bounds_size.y, 1.0)
	return Rect2(origin, bounds_size)


func get_spawn_x(margin: float = DEFAULT_SPAWN_MARGIN_X) -> float:
	return get_play_rect().end.x + margin


func get_random_spawn_y(margin: float = 30.0) -> float:
	var play_rect := get_play_rect()
	var min_y := play_rect.position.y + margin
	var max_y := play_rect.end.y - margin
	if max_y < min_y:
		return play_rect.get_center().y
	return randf_range(min_y, max_y)


func get_ready_position() -> Vector2:
	var play_rect := get_play_rect()
	return Vector2(play_rect.end.x - 252.0, play_rect.get_center().y)


func get_boss_spawn_position() -> Vector2:
	var play_rect := get_play_rect()
	return Vector2(play_rect.end.x - 52.0, play_rect.get_center().y)


func _on_viewport_size_changed() -> void:
	play_area_changed.emit(get_play_rect())
