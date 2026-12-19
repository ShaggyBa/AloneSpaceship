extends Control

@onready var game_data = SaveFile.game_data




var is_paused = false: set = set_is_paused
var main_menu = "res://src/UI/MainMenu/Menu.tscn"



func _ready():
	self.is_paused = !is_paused
	self.is_paused = !is_paused

func _unhandled_input(event):
	if event.is_action_pressed("pause"):
		if RunState.is_player_dead():
			return
		self.is_paused = !is_paused


func set_is_paused(value):
	is_paused = value
	get_tree().paused = is_paused
		
#	update_score()
	visible = is_paused
	_set_compact_bonus_bar_visible(not is_paused)
	if is_paused:
		var hud := get_parent().get_parent() if get_parent() != null else null
		if hud != null and hud.has_method("refresh_pause_stats"):
			hud.refresh_pause_stats()


func _set_compact_bonus_bar_visible(should_show: bool) -> void:
	var hud_root := get_parent()
	if hud_root == null:
		return
	var bonus_row := hud_root.get_node_or_null("BonusHudRow")
	if bonus_row != null:
		bonus_row.visible = should_show
	var progress_bar := hud_root.get_node_or_null("LevelProgressBar")
	if progress_bar != null:
		progress_bar.visible = should_show
	if bonus_row != null:
		return
	var compact_bar := hud_root.get_node_or_null("PassiveBonusBar")
	if compact_bar != null:
		compact_bar.visible = should_show


func _on_ResumeBtn_pressed():
	self.is_paused = false


func _on_QuitBtn_pressed()->void:
	get_tree().change_scene_to_file(main_menu)
	

func _on_PauseBtn_pressed():
	self.is_paused = !is_paused


func update_score():
	$CenterContainer/Menu/HighScoreCounter.text = str(game_data.score)


func _on_TryBtn_pressed()->void:
	queue_free()
	get_tree().reload_current_scene()
