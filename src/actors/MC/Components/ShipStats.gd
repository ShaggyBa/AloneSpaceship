extends Node
class_name ShipStats

signal stats_changed(snapshot: Dictionary)
signal health_changed(current_hp: int, max_hp: int)
signal died

@export var base_max_hp: int = 5
@export var base_horizontal_speed: float = 200.0
@export var base_vertical_speed: float = 300.0
@export var base_damage: int = 1
@export var base_shoot_delay: float = 0.5
@export var min_shoot_delay: float = 0.05

var current_hp: int = 5
var passive_max_hp_bonus: int = 0
var passive_horizontal_speed_bonus: float = 0.0
var passive_vertical_speed_bonus: float = 0.0
var passive_damage_bonus: int = 0
var passive_shoot_delay_bonus: float = 0.0
var temporary_damage_multiplier: float = 1.0
var is_invincible: bool = false
var is_damage_up: bool = false
var shoot_delay_bonus_count: int = 0


func configure(max_hp: int, horizontal_speed: float, vertical_speed: float, damage: int, shoot_delay: float) -> void:
	base_max_hp = max_hp
	base_horizontal_speed = horizontal_speed
	base_vertical_speed = vertical_speed
	base_damage = damage
	base_shoot_delay = shoot_delay
	current_hp = max_hp
	_emit_changed()


func get_max_hp() -> int:
	return base_max_hp + passive_max_hp_bonus


func get_horizontal_speed() -> float:
	return base_horizontal_speed + passive_horizontal_speed_bonus


func get_vertical_speed() -> float:
	return base_vertical_speed + passive_vertical_speed_bonus


func get_damage() -> int:
	return int(round((base_damage + passive_damage_bonus) * temporary_damage_multiplier))


func get_shoot_delay() -> float:
	return max(base_shoot_delay - passive_shoot_delay_bonus, min_shoot_delay)


func get_snapshot() -> Dictionary:
	return {
		"hp": current_hp,
		"max_hp": get_max_hp(),
		"speed": (get_horizontal_speed() + get_vertical_speed()) / 2.0,
		"horizontal_speed": get_horizontal_speed(),
		"vertical_speed": get_vertical_speed(),
		"shoot_delay": get_shoot_delay(),
		"damage": get_damage(),
		"is_invincible": is_invincible,
		"is_damage_up": is_damage_up
	}


func take_damage(amount: float) -> void:
	if amount <= 0.0:
		return
	current_hp = max(current_hp - int(ceil(amount)), 0)
	_emit_changed()
	if current_hp <= 0:
		died.emit()


func heal(amount: float) -> void:
	if amount <= 0.0:
		return
	current_hp = min(current_hp + int(round(amount)), get_max_hp())
	_emit_changed()


func add_passive_damage(amount: int = 2) -> void:
	passive_damage_bonus += amount
	_emit_changed()


func add_passive_speed(percent: float = 0.05, max_speed: float = 900.0) -> void:
	var horizontal_bonus: float = floor(get_horizontal_speed() * percent)
	var vertical_bonus: float = floor(get_vertical_speed() * percent)
	passive_horizontal_speed_bonus += max(min(horizontal_bonus, max_speed - get_horizontal_speed()), 0.0)
	passive_vertical_speed_bonus += max(min(vertical_bonus, max_speed - get_vertical_speed()), 0.0)
	_emit_changed()


func add_passive_shoot_speed(amount: float = 0.05) -> void:
	if get_shoot_delay() <= min_shoot_delay:
		return
	shoot_delay_bonus_count += 1
	passive_shoot_delay_bonus += amount / (sqrt(shoot_delay_bonus_count) + amount)
	_emit_changed()


func add_passive_max_hp(amount: int) -> void:
	if amount <= 0:
		return
	passive_max_hp_bonus += amount
	current_hp += amount
	_emit_changed()


func set_temporary_damage_multiplier(multiplier: float) -> void:
	temporary_damage_multiplier = max(multiplier, 0.0)
	is_damage_up = not is_equal_approx(temporary_damage_multiplier, 1.0)
	_emit_changed()


func set_damage_up(value: bool) -> void:
	is_damage_up = value
	_emit_changed()


func set_invincible(value: bool) -> void:
	is_invincible = value
	_emit_changed()


func _emit_changed() -> void:
	var snapshot := get_snapshot()
	health_changed.emit(current_hp, get_max_hp())
	stats_changed.emit(snapshot)
