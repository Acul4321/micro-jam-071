extends Node2D

const fade_duration : float = 1.0
const GAME_TIMELINE := "game"
const CONSCIOUSNESS_FADE_DURATION := 10.0
@onready var ui: Control = %UI
@onready var caffeine_hud: CanvasLayer = %CaffeineHUD
@onready var consciousness_overlay: ColorRect = %ConsciousnessOverlay
@onready var consciousness_material: ShaderMaterial = consciousness_overlay.material

@onready var bg_opening: Sprite2D = %bgOpening
@onready var bg_interior: Sprite2D = %bgInterior

var consciousness_tween: Tween

func _ready() -> void:
	Dialogic.signal_event.connect(_on_dialogic_signal_event)
	caffeine_hud.hide()
	consciousness_overlay.hide()
	consciousness_overlay.modulate.a = 0.0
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
	if bool(argument.get("dead", false)):
		_start_consciousness_loss()

	if argument.has("scene"):
		match argument["scene"]:
			"bg_opening":
				change_scene(bg_opening)
			"bg_interior":
				change_scene(bg_interior)
			_:
				push_warning("Unknown scene in Dialogic signal: %s" % argument["scene"])

func _start_consciousness_loss() -> void:
	if consciousness_tween and consciousness_tween.is_running():
		return

	consciousness_overlay.show()
	consciousness_overlay.modulate.a = 0.0
	consciousness_material.set_shader_parameter("progress", 0.0)
	consciousness_tween = create_tween()
	consciousness_tween.tween_method(
		_set_consciousness_progress,
		0.0,
		1.0,
		CONSCIOUSNESS_FADE_DURATION
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	consciousness_tween.parallel().tween_property(
		consciousness_overlay,
		"modulate:a",
		1.0,
		CONSCIOUSNESS_FADE_DURATION
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func _set_consciousness_progress(progress: float) -> void:
	consciousness_material.set_shader_parameter("progress", progress)
	
func change_scene(scene):
	if scene == %bgOpening:
		bg_opening.visible = true
		bg_interior.visible = false
	else:
		bg_opening.visible = false
		bg_interior.visible = true
