extends Area2D

@export var disappear_quest = -1
@export var display_text = ""

@onready var target: Marker2D = $target
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready():
    Server.Player.achievements_loaded.connect(check_defeated)
    if Server.Player:
        check_defeated()


func check_defeated():
    if Server.Player.boss_achievements.get(name, false):
        self.queue_free()

var await_stay = false
func _on_mouse_detector_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int):
    if Input.is_action_just_released("Click") and !WorldManager.move_locked():
        WorldManager.player.new_target(target.global_position)
        if !await_stay:
            await_stay = true
            await WorldManager.player.staying
            if target.global_position.distance_to(WorldManager.player.global_position) < 50:
                UiManager.block_all_inputs("elementum")

                if Server.Player.all_miscrits_dead():
                    Ui.setup_location_header(tr("GHEAL_YOUR_MISCRITS_FIRST"))
                    await Utils.sleep(0.5)
                    UiManager.release_inputs_block("elementum")
                    await_stay = false
                    return

                var res = await Server.create_boss_battle(display_text)
                if not res or not res["success"]:
                    Ui.setup_location_header(tr("GFAILED_TO_ENTER_BATTLE"))
                else:
                    Server.current_battle_id = res["data"]["matchId"]
                    await ScreenTransition.screen_transition(1)
                    Loader.add_scene_to_load("res://scenes/battle/battle.tscn", 1, false)

                UiManager.release_inputs_block("elementum")

            WorldManager.player.look_at_position(self.position)
            await_stay = false


func _on_mouse_detector_mouse_entered() -> void :
    WorldManager.world_mouse_enter(self, display_text)
    pass


func _on_mouse_detector_mouse_exited() -> void :
    WorldManager.world_mouse_exit()
    pass


func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        WorldManager.player.new_target_kill(target.global_position)
        UiManager.block_all_inputs("moving_to_npc")
        await WorldManager.player.staying
        UiManager.release_inputs_block("moving_to_npc")
        WorldManager.player.look_at_position(self.position)
