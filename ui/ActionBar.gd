# ---------------------------
# ui/ActionBar.gd
# ---------------------------
extends HBoxContainer

func _ready() -> void:
    StateRouter.state_changed.connect(_rebuild)
    _rebuild(StateRouter.get_current_state_id())

func _clear_children():
    for c in get_children():
        c.queue_free()

func _rebuild(_state_id: String) -> void:
    _clear_children()
    var options := StateRouter.get_options()
    for to_state in options:
        var btn := Button.new()
        btn.text = to_state.capitalize()
        btn.pressed.connect(Callable(StateRouter, "go_to").bind(to_state))
        add_child(btn)
