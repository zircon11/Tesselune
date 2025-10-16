# ---------------------------
# scripts/Main.gd
# ---------------------------
extends Control

@onready var back_btn: Button = $Header/Back
@onready var title: Label = $Header/Title

func _ready() -> void:
    StateRouter.set_mount($ScreenRoot)
    StateRouter.state_changed.connect(_on_state_changed)
    back_btn.pressed.connect(StateRouter.back)
    _refresh_back()
    # Start at entry once mount is set
    if StateRouter.get_current_state_id() == "":
        StateRouter.go_to("entry")

func _on_state_changed(state_id: String) -> void:
    title.text = "FSM Demo — %s" % state_id
    _refresh_back()

func _refresh_back() -> void:
    back_btn.disabled = not StateRouter.can_back()
