extends TextureButton
class_name TeleportLocation

@export var location_name: String
@export var location: String
@export var areaId: int
@export var requirement: String
@export var ticket: String

var unlocked: bool = false

func _ready():
    if not requirement and not ticket:
        unlocked = true

    if requirement and Server.Player.boss_achievements.get(requirement, false):
        unlocked = true

    if ticket and Server.Player.tickets.get(ticket, false):
        unlocked = true

    if location == "miscrian_jungle":
        unlocked = check_miscrian_jungle()

    if not unlocked:
        mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
        modulate = Color(0.5, 0.5, 0.5)


func check_miscrian_jungle() -> bool:
    if not "vi_intro_nox_talk" in LocalData.one_time_events:
        if not Server.Player.boss_achievements.get("magicite_warden"):
            return false
    return true

func _on_pressed() -> void :
    if not unlocked:
        return
    WorldManager.update_user_location(location, areaId)
    owner._on_close_pressed()


func _on_mouse_entered() -> void :
    if unlocked:
        modulate = Color(1.2, 1.2, 1.2)
        UiManager.spawn_tooltip("Teleport to %s" % tr(location_name))
    else:
        UiManager.spawn_tooltip("This location is locked")


func _on_mouse_exited() -> void :
    if unlocked:
        modulate = Color(1.0, 1.0, 1.0)
    UiManager.delete_tooltip()
