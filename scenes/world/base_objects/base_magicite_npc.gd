extends Area2D

@export var display_text = ""
@export var npc_dialogue_name = ""

@onready var target: Marker2D = $target
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready():
    Server.Player.achievements_loaded.connect(check_defeated)
    if Server.Player:
        check_defeated()

func check_defeated():
    if Server.Player.boss_achievements.get(name, false):
        self.queue_free()

func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        WorldManager.player.new_target_kill(target.global_position)
        UiManager.block_all_inputs("moving_to_npc")
        await WorldManager.player.staying
        UiManager.release_inputs_block("moving_to_npc")
        check_user_entered()


func _on_body_exited(_body: Node2D) -> void :
    pass


func _on_mouse_entered() -> void :
    WorldManager.world_mouse_enter(self, display_text)


func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()


func _on_player_detector_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void :
    return


func _on_pressed() -> void :
    WorldManager.player.new_target(target.global_position)
    await WorldManager.player.staying
    check_user_entered()


func check_user_entered():
    if !WorldManager.move_locked():
        if target.global_position.distance_to(WorldManager.player.global_position) > 20:
            return
        UiManager.add_dialogue(display_text, npc_dialogue_name, self)
        WorldManager.player.look_at_position(self.position)
