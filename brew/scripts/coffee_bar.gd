extends ProgressBar

const STARTING_CAFFEINE_LEVEL := 100.0
const TWEEN_DURATION := 0.6

var caffeine_tween: Tween
var lowest_caffeine_level := STARTING_CAFFEINE_LEVEL
var last_coffee_value := 0.0

func _ready() -> void:
	min_value = 0.0
	max_value = 100.0
	value = STARTING_CAFFEINE_LEVEL
	last_coffee_value = float(Dialogic.VAR.get_variable("coffee", 0))
	Dialogic.VAR.variable_changed.connect(_on_dialogic_variable_changed)

func _on_dialogic_variable_changed(info: Dictionary) -> void:
	if info.get("variable", "") == "coffee":
		var coffee := float(info.get("new_value", Dialogic.VAR.get_variable("coffee", 0)))
		if coffee < last_coffee_value:
			var decrease := last_coffee_value - coffee
			lowest_caffeine_level = maxf(0.0, lowest_caffeine_level - decrease * 25.0)
		last_coffee_value = coffee
		_tween_to_lowest_level()

func _tween_to_lowest_level() -> void:
	var target_level := lowest_caffeine_level

	if is_equal_approx(value, target_level):
		return
	if caffeine_tween and caffeine_tween.is_running():
		caffeine_tween.kill()

	caffeine_tween = create_tween()
	caffeine_tween.tween_property(self, "value", target_level, TWEEN_DURATION) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
