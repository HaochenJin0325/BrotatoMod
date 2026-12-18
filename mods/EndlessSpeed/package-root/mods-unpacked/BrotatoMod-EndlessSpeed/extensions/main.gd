extends "res://main.gd"

var _endless_speed_factor := 1.0
var _endless_speed_previous := 1.0
var _endless_speed_applied := false


func _ready() -> void:
	if not RunData.is_endless_run or RunData.current_wave <= 20:
		return
	# Keep the full simulation timeline, including late spawns and half-wave effects.
	var steps: int = min(RunData.current_wave - 20, 6)
	_endless_speed_factor = 60.0 / (60.0 - steps * 5.0)
	_wave_timer_label.set_process(false)
	_endless_speed_update_clock()
	_pause_menu.connect("paused", self, "_endless_speed_restore")
	_pause_menu.connect("unpaused", self, "_endless_speed_resume")
	_endless_speed_resume()


func _process(_delta: float) -> void:
	if _endless_speed_applied:
		_endless_speed_update_clock()


func _endless_speed_update_clock() -> void:
	var seconds: float = _wave_timer.time_left / _endless_speed_factor
	_wave_timer_label.text = str(int(ceil(max(0.0, seconds - 0.00001))))


func _endless_speed_resume() -> void:
	if _endless_speed_applied or _cleaning_up or get_tree().paused or _wave_timer.paused:
		return
	_endless_speed_previous = Engine.time_scale
	Engine.time_scale = _endless_speed_previous * _endless_speed_factor
	_endless_speed_applied = true


func _endless_speed_restore() -> void:
	if not _endless_speed_applied:
		return
	if is_equal_approx(Engine.time_scale, _endless_speed_previous * _endless_speed_factor):
		Engine.time_scale = _endless_speed_previous
	_endless_speed_applied = false


func clean_up_room() -> void:
	if _endless_speed_applied:
		_endless_speed_update_clock()
	_endless_speed_restore()
	.clean_up_room()


func _exit_tree() -> void:
	_endless_speed_restore()
