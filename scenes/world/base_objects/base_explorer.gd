extends Node2D

@export var display_text: String = ""
@export var npc_dialogue_name: String = ""
@export var boss_quest: String = ""
@export var spawn_weekdays: Array[int] = []

@onready var target: Marker2D = $target


func _ready() -> void :
    Server.Player.achievements_loaded.connect(check_destroy)
    check_destroy()


func check_destroy():
    var datetime = Time.get_datetime_dict_from_unix_time(Time.get_unix_time_from_system())
    if boss_quest and not Server.Player.boss_achievements.get(boss_quest, false):
        return
    if not datetime["weekday"] in spawn_weekdays:
        self.queue_free()


func _on_mouse_entered() -> void :
    WorldManager.world_mouse_enter(self, display_text)

func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()

func _on_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void :
    return

func _on_pressed():
    WorldManager.player.new_target(target.global_position)
    await WorldManager.player.staying
    check_user_entered()
    pass

func check_user_entered():
    if !WorldManager.move_locked():
        if target.global_position.distance_to(WorldManager.player.global_position) > 20:
            return
        UiManager.add_dialogue(display_text, npc_dialogue_name, self)
        WorldManager.player.look_at_position(self.position)
