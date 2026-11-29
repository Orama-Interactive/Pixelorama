extends Node

signal twist(angle: float, center: Vector2)
signal multi_tap(fingers: int, position: Vector2)

const TAP_TIME_LIMIT := 0.25
const TAP_MOVE_LIMIT := 20.0
const TAP_RELEASE_WINDOW := 0.12
const TWIST_DEADZONE := 0.02
const TWIST_MIN_SPREAD := 40.0

var _presses: Dictionary[int, Vector2] = {}
var _last: Dictionary[int, Vector2] = {}
var _press_time := 0.0
var _moved := false
var _last_release_time := -1.0
var _prev_angle := 0.0
var _have_prev := false

var _tap_fingers := 0
var _tap_center := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)


func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if _presses.is_empty():
			_press_time = Time.get_ticks_msec() / 1000.0
			_moved = false
			_have_prev = false
			_last_release_time = -1.0
			_tap_fingers = 0
			_tap_center = Vector2.ZERO
		_presses[event.index] = event.position
		_last[event.index] = event.position
		_tap_fingers = _presses.size()
		if _tap_fingers >= 2:
			_cancel_active_stroke()
		_tap_center = (_tap_center * (_tap_fingers - 1) + event.position) / _tap_fingers
	else:
		if not _presses.has(event.index):
			return
		_last[event.index] = event.position
		if event.position.distance_to(_presses[event.index]) > TAP_MOVE_LIMIT:
			_moved = true
		_presses.erase(event.index)
		_last.erase(event.index)
		_last_release_time = Time.get_ticks_msec() / 1000.0

		if _presses.is_empty():
			_emit_tap_attempt()


func _emit_tap_attempt() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var held := now - _press_time
	var quick_release := _last_release_time - _press_time <= TAP_RELEASE_WINDOW
	if not _moved and held <= TAP_TIME_LIMIT and quick_release:
		multi_tap.emit(_tap_fingers, _tap_center)


func _on_drag(event: InputEventScreenDrag) -> void:
	if not _presses.has(event.index):
		return
	_last[event.index] = event.position
	if event.position.distance_to(_presses[event.index]) > TAP_MOVE_LIMIT:
		_moved = true
	_update_twist()


func _update_twist() -> void:
	if _last.size() < 2:
		return
	var keys := _last.keys()
	keys.sort()
	var a := _last[keys[0]]
	var b := _last[keys[1]]
	if a.distance_to(b) < TWIST_MIN_SPREAD:
		_have_prev = false
		return

	var angle := (b - a).angle()
	if not _have_prev:
		_prev_angle = angle
		_have_prev = true
		return

	var delta := wrapf(angle - _prev_angle, -PI, PI)
	_prev_angle = angle
	if absf(delta) < TWIST_DEADZONE:
		return
	twist.emit(delta, (a + b) * 0.5)


func _cancel_active_stroke() -> void:
	if Tools.active_button == -1:
		return
	Tools.get_tool(Tools.active_button).tool_node.cancel_tool()
	Tools.active_button = -1
