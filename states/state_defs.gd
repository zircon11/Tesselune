extends Resource

const STATES := {
    "menu": {
        "scene": "res://scenes/MainMenu.tscn",
        "transitions": ["daily", "game", "settings", "credits"],
        "back": false
    },
    "daily": {
        "scene": "res://scenes/DailyChallenge.tscn",
        "transitions": ["daily_result"],
        "back": true
    },
    "daily_result": {
        "scene": "res://scenes/DailyResult.tscn",
        "transitions": [],
        "back": true
    },
    "game": {
        "scene": "res://scenes/Game.tscn",
        "transitions": [],
        "back": true
    },
    "settings": {
        "scene": "res://scenes/Settings.tscn",
        "transitions": [],
        "back": true
    },
    "credits": {
        "scene": "res://scenes/Credits.tscn",
        "transitions": [],
        "back": true
    }
}
