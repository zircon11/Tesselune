extends Node

# ------------------------------------------------------------------
# Finite-State Router for scene/canvas navigation
# ------------------------------------------------------------------
# Usage:
#   StateRouter.set_mount($YourContainer)
#   StateRouter.go_to("menu")
#   StateRouter.back()
# ------------------------------------------------------------------

const DEF: Dictionary = preload("res://states/state_defs.gd").STATES

var _stack: Array[String] = []        # history of visited states
var _current: String = ""             # current state id
var _ctx: Dictionary = {}             # optional payload/context
var _mount: Node = null               # where scenes are placed

signal state_changed(state_id: String)

# ------------------------------------------------------------------
# Setup
# ------------------------------------------------------------------
func set_mount(node: Node) -> void:
	_mount = node


func _ready() -> void:
	# Called automatically when autoload is ready
	# Wait for mount to be set from MainMenu or entry scene.
	pass


# ------------------------------------------------------------------
# Navigation
# ------------------------------------------------------------------
func can_go_to(to_state: String) -> bool:
	if not DEF.has(to_state):
		return false
	if _current == "":
		return true
	var transitions: Array = DEF[_current].get("transitions", [])
	return to_state in transitions


func go_to(to_state: String, ctx: Dictionary = {}) -> void:
	if not DEF.has(to_state):
		push_error("Unknown state: %s" % to_state)
		return
	if _current != "" and not can_go_to(to_state):
		push_error("Illegal transition %s -> %s" % [_current, to_state])
		return
	if _current != "" and DEF[_current].get("back", false):
		_stack.append(_current)
	_ctx = ctx
	_load_state_scene(to_state)


func back() -> void:
	if _stack.is_empty():
		return
	var prev: String = _stack.pop_back()
	_load_state_scene(prev)


func can_back() -> bool:
	return not _stack.is_empty()


# ------------------------------------------------------------------
# Internal loader
# ------------------------------------------------------------------
func _load_state_scene(state_id: String) -> void:
	if _mount == null:
		push_error("StateRouter mount not set. Call set_mount() from MainMenu or entry scene.")
		return

	# Clear previous children
	for c in _mount.get_children():
		c.queue_free()

	# Load next scene
	var path: String = DEF[state_id]["scene"]
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("Cannot load scene '%s' for state '%s'" % [path, state_id])
		return

	var node: Node = packed.instantiate()
	_mount.add_child(node)

	_current = state_id

	# Optional hook
	if node.has_method("on_enter"):
		node.call("on_enter", _ctx)

	emit_signal("state_changed", _current)


# ------------------------------------------------------------------
# Helpers
# ------------------------------------------------------------------
func get_current_state_id() -> String:
	return _current


func get_options() -> Array[String]:
	if _current == "":
		return []
	var transitions: Array = DEF[_current].get("transitions", [])
	return transitions.duplicate(true)
