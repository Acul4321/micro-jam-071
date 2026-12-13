extends ProgressBar

const STARTING_CAFFEINE_LEVEL := 50.0
const TWEEN_DURATION := 0.6

var caffeine_tween: Tween

func _ready() -> void:
	min_value = 0.0
	max_value = 100.0
	value = STARTING_CAFFEINE_LEVEL
	Dialogic.VAR.variable_changed.connect(_on_dialogic_variable_changed)
	_update_caffeine_level()

func _on_dialogic_variable_changed(info: Dictionary) -> void:
	if info.get("variable", "") in ["coffee_up", "coffee_down"]:
		_update_caffeine_level()

func _update_caffeine_level() -> void:
	var coffee_up := maxf(float(Dialogic.VAR.get_variable("coffee_up", 0)), 0.0)
	var coffee_down := maxf(float(Dialogic.VAR.get_variable("coffee_down", 0)), 0.0)
	var total_choices := coffee_up + coffee_down
	var target_level := STARTING_CAFFEINE_LEVEL

	if total_choices > 0.0:
		target_level = coffee_up / total_choices * 100.0

	if is_equal_approx(value, target_level):
		return
	if caffeine_tween and caffeine_tween.is_running():
		caffeine_tween.kill()

	caffeine_tween = create_tween()
	caffeine_tween.tween_property(self, "value", target_level, TWEEN_DURATION) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
