extends Area2D

@export var display_text: String = ""
@export var npc_dialogue_name: String = ""
@export var requirement: String = ""

@onready var target: Marker2D = $target


func _ready() -> void :
    if npc_dialogue_name == "Mt. Gemma Guard":
        if Server.Player.boss_achievements.get(requirement, false):
            self.queue_free()

func _on_mouse_entered() -> void :
    WorldManager.world_mouse_enter(self, display_text)

func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()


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


func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        if requirement != "" and !Server.Player.boss_achievements.get(requirement, false):
            WorldManager.player.new_target_kill(target.global_position)
            UiManager.block_all_inputs("moving_to_npc")
            await WorldManager.player.staying
            UiManager.release_inputs_block("moving_to_npc")
            check_user_entered()
