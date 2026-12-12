extends Node2D

const fade_duration : float = 1.0
@onready var ui: Control = %UI

var gameTimeline : DialogicTimeline = preload("res://assets/dialogic/timelines/game.dtl")

func _on_play_button_pressed() -> void:
	#fade out UI
	var tween := create_tween()
	tween.tween_property(ui, "modulate:a", 0.0, fade_duration)
	await tween.finished

	# start sequence
	Dialogic.start(gameTimeline)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
