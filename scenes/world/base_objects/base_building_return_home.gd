extends Node2D
@export var display_text: String = ""
@export var spawn_point: String = "none"
@export var clickable: bool = true

func _ready() -> void :
    $capture_mouse.visible = clickable

func _on_mouse_entered() -> void :
    WorldManager.world_mouse_enter(self, display_text)

func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()

func _on_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void :
    if Input.is_action_just_released("Click"):
        _on_pressed()

func _on_pressed():
    WorldManager.player.new_target($Marker2D.global_position)
    await WorldManager.player.staying
    if $Marker2D.global_position.distance_to(WorldManager.player.global_position) < 20:
        WorldManager.update_user_location(Utils.get_previous_home(), 6, spawn_point)
