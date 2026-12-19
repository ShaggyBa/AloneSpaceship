extends Control

const ICON_SIZE := 16.0
const RING_WIDTH := 1.5

var icon: Texture2D = null
var remaining_ratio: float = 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(24, 24)
	visible = false


func set_icon(texture: Texture2D) -> void:
	icon = texture
	queue_redraw()


func set_remaining_ratio(ratio: float) -> void:
	remaining_ratio = clampf(ratio, 0.0, 1.0)
	queue_redraw()


func show_bonus(ratio: float = 1.0) -> void:
	visible = true
	set_remaining_ratio(ratio)


func hide_bonus() -> void:
	visible = false
	remaining_ratio = 0.0


func _draw() -> void:
	var side := minf(size.x, size.y)
	var center := size * 0.5
	var radius := side * 0.5 - RING_WIDTH
	_draw_radial_timer(center, radius)

	if icon == null:
		return

	var icon_extent := Vector2(ICON_SIZE, ICON_SIZE)
	var dest := Rect2(center - icon_extent * 0.5, icon_extent)
	draw_texture_rect(icon, dest, false)


func _draw_radial_timer(center: Vector2, radius: float) -> void:
	if remaining_ratio <= 0.0:
		return

	var start_angle := -PI * 0.5
	var sweep := TAU * remaining_ratio
	var point_count := maxi(8, int(ceil(48.0 * remaining_ratio)))
	draw_arc(
		center,
		radius,
		start_angle,
		start_angle + sweep,
		point_count,
		Color(1, 1, 1, 1),
		RING_WIDTH,
		true
	)
