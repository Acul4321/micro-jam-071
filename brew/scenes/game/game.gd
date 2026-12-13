extends Node2D

const fade_duration : float = 1.0
const GAME_TIMELINE := "game"
@onready var ui: Control = %UI

func _on_play_button_pressed() -> void:
	# check for dialogic : DEBUGGING
	if not Dialogic.timeline_exists(GAME_TIMELINE):
		push_error("Dialogic timeline '%s' is missing from the exported project." % GAME_TIMELINE)
		return

	#fade out UI
	var tween := create_tween()
	tween.tween_property(ui, "modulate:a", 0.0, fade_duration)
	await tween.finished
	%UI.visible = false

	# start sequence
	Dialogic.start(GAME_TIMELINE)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
