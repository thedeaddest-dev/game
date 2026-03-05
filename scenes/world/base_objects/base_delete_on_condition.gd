extends Area2D
@export var display_text: String = ""
@export var requirement: String = ""

func _ready() -> void :
    Server.Player.achievements_loaded.connect(check_requirement)
    check_requirement()

func check_requirement():
    if Server.Player.boss_achievements.get(requirement, false):
        self.queue_free()


func _on_mouse_entered() -> void :
    if display_text:
        WorldManager.world_mouse_enter(self, display_text)

func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()
