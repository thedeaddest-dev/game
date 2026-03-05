class_name base_searchable_object
extends Node2D

var cooldown_timestamp: int
var mouse_entered: bool = false
var clicked: bool = false

func _ready() -> void :
    set_process(false)
    set_physics_process(false)
    set_process_internal(false)
    set_physics_process_internal(false)
    set_process_shortcut_input(false)
    set_process_unhandled_input(false)
    set_process_unhandled_key_input(false)
    set_process_input(false)


func can_search():
    if cooldown_timestamp == 0:
        return true
    return get_cd_time_left() <= 0

func get_cd_time_left() -> int:
    return (cooldown_timestamp - int(Time.get_unix_time_from_system()))

func _on_mouse_entered() -> void :
    mouse_entered = true
    if !get_parent().get("searchable"):
        return
    if !is_instance_valid(WorldManager.mouse_entered_object):
        if can_search():
            WorldManager.world_mouse_enter(self, tr("GWORLD_SEARCH_FOR_MISCRIT"))
        else:
            if self.has_node("cooldown_timer"):
                self.remove_child(self.get_node("cooldown_timer"))
            var timer_hit: Timer = Timer.new()
            self.add_child(timer_hit)
            timer_hit.name = "cooldown_timer"
            timer_hit.start()
            timer_hit.timeout.connect(display_cooldown)
            WorldManager.world_mouse_enter(self, tr("GWORLD_COOLDOWN") % (get_cd_time_left()))


func display_cooldown():
    if !mouse_entered or !is_instance_valid(WorldManager.world_mouse):
        self.get_node("cooldown_timer").stop()
        self.remove_child(self.get_node("cooldown_timer"))
        return
    if can_search():
        WorldManager.world_mouse.get_node("%title").text = tr("GWORLD_SEARCH_FOR_MISCRIT")
        self.get_node("cooldown_timer").stop()
        self.remove_child(self.get_node("cooldown_timer"))
        return

    WorldManager.world_mouse.get_node("%title").text = tr("GWORLD_COOLDOWN") % (get_cd_time_left())


func _on_mouse_exited() -> void :
    mouse_entered = false
    WorldManager.object_mouse_exit(self)

func _on_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void :
    if !get_parent().get("searchable"):
        return
    if Input.is_action_just_pressed("Click"):
        clicked = true
    elif Input.is_action_just_released("Click"):
        if clicked:
            WorldManager.user_want_search(self)


func check_user_entered():
    if global_position.distance_to(WorldManager.player.global_position) > 300:
        return false
    return true
