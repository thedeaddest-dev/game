extends Node

@export var requirement: String = ""
@export var only_at_start: bool = false

func _ready() -> void :
    if not only_at_start:
        Server.Player.achievements_loaded.connect(check_requirement)
    check_requirement()

func check_requirement():
    if Server.Player.boss_achievements.get(requirement, false):
        self.queue_free()
