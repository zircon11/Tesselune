# ---------------------------
# states/state_defs.gd
# ---------------------------
extends Resource

const STATES := {
    "entry": {
        "scene": "res://scenes/EntryCanvas.tscn",
        "transitions": ["daily", "settings", "credits"],
        "back": false
    },
    "daily": {
        "scene": "res://scenes/DailyCanvas.tscn",
        "transitions": ["daily_result"],
        "back": true
    },
    "daily_result": {
        "scene": "res://scenes/DailyResult.tscn",
        "transitions": [],
        "back": true
    },
    "settings": {
        "scene": "res://scenes/SettingsCanvas.tscn",
        "transitions": [],
        "back": true
    },
    "credits": {
        "scene": "res://scenes/CreditsCanvas.tscn",
        "transitions": [],
        "back": true
    }
}
