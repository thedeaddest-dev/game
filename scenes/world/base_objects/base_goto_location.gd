extends StaticBody2D
@export var location: String = ""
@export var area: int = 1
@export var spawn_point: String = "none"
@export var display_text: String = "Exit"
@export var disabled = false


func _on_mouse_entered() -> void :
    if disabled:
        return
    WorldManager.world_mouse_enter(self, display_text)


func _on_mouse_exited() -> void :
    if disabled:
        return
    WorldManager.world_mouse_exit()


func _on_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void :
    if disabled or WorldManager.move_locked():
        return
    if Input.is_action_just_released("Click"):
        WorldManager.player.new_target($Marker2D.global_position)
        await WorldManager.player.staying
        if $Marker2D.global_position.distance_to(WorldManager.player.global_position) < 20:
            WorldManager.update_user_location(location, area, spawn_point)
