extends Node2D
@export var display_text: String = ""
@export var location: String = ""
@export var area: int = 1
@export var spawn_point: String = "none"
@export var clickable: bool = true
@export var hide_capture_mouse_if_not_clickable: bool = false
@export var requirement: String = ""

func _ready() -> void :
    Server.Player.achievements_loaded.connect(check_requirement_deletion_node)
    Server.Player.achievements_loaded.connect(set_capture_mouse_visible)
    check_requirement_deletion_node()
    set_capture_mouse_visible()

func set_capture_mouse_visible():
    if check_allowed():
        $capture_mouse.visible = true
    else:
        if hide_capture_mouse_if_not_clickable:
            $capture_mouse.visible = false
        else:
            $capture_mouse.visible = true

func check_requirement_deletion_node():
    if Server.Player.boss_achievements.get(requirement, false):
        var node = get_node_or_null("%requirement_deletion")
        if is_instance_valid(node):
            node.queue_free()

func check_allowed() -> bool:
    if requirement and !Server.Player.boss_achievements.get(requirement, false):
        return false
    return clickable

func _on_mouse_entered() -> void :
    if !check_allowed():
        return
    WorldManager.world_mouse_enter(self, display_text)

func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()

func _on_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void :
    if Input.is_action_just_released("Click"):
        _on_pressed()

func _on_pressed():
    if !check_allowed():
        return
    WorldManager.player.new_target($Marker2D.global_position)
    await WorldManager.player.staying
    if $Marker2D.global_position.distance_to(WorldManager.player.global_position) < 20:
        WorldManager.update_user_location(location, area, spawn_point)
