extends Node2D

const fade_duration : float = 1.0
const GAME_TIMELINE := "game"
@onready var ui: Control = %UI
@onready var caffeine_hud: CanvasLayer = %CaffeineHUD

@onready var bg_opening: Sprite2D = %bgOpening
@onready var bg_interior: Sprite2D = %bgInterior

func _ready() -> void:
	Dialogic.signal_event.connect(_on_dialogic_signal_event)
	caffeine_hud.hide()
	change_scene(bg_opening)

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

func _on_dialogic_signal_event(argument: Variant) -> void:
	if not argument is Dictionary:
		return

	if argument.has("caffeine_toggle"):
		caffeine_hud.visible = bool(argument["caffeine_toggle"])

	if argument.has("scene"):
		match argument["scene"]:
			"bg_opening":
				change_scene(bg_opening)
			"bg_interior":
				change_scene(bg_interior)
			_:
				push_warning("Unknown scene in Dialogic signal: %s" % argument["scene"])
	
func change_scene(scene):
	if scene == %bgOpening:
		bg_opening.visible = true
		bg_interior.visible = false
	else:
		bg_opening.visible = false
		bg_interior.visible = true
