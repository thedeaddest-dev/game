extends CanvasLayer
@onready var block_screen: Control = %block_screen
@onready var click_to_play_animator: AnimationPlayer = %click_to_play_animator

const DIALOGUE_NODE = preload("res://scenes/tutorial/dialogue.tscn")
const ARROW_NODE = preload("res://scenes/tutorial/arrow.tscn")
signal step_finished

var tutorial_data = [
    {"type": "setup_player"}, 
    {"type": "intro_click"}, 
    {"type": "spawn_outfit"}, 
    {"type": "await_step"}, 
    {"type": "intro_exit_final"}, 
    {"type": "intro"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "block_screen", "dialogue": "step_1"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "add_first_miscrit_flue"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "await_step", "create_arrow": "keep_first_miscrit"}, 
    {"type": "block_screen", "time": 1.0}, 
    {"type": "release_move_lock"}, 
    {"type": "make_ui_visible"}, 
    {"type": "limit_input", "name": "bush", "dialogue": "step_2"}, 
    {"type": "block_screen", "time": 1.0}, 
    {"type": "acquire_move_lock"}, 
    {"type": "block_screen"}, 
    {"type": "block_screen", "time": 0.1}, 
    {"type": "limit_input", "name": "press_burn", "dialogue": "step_3"}, 
    {"type": "block_screen"}, 
    {"type": "limit_input", "name": "click_capture", "dialogue": "step_4"}, 
    {"type": "block_screen", "time": 5.3}, 
    {"type": "await_step", "create_arrow": "capture_continue"}, 
    {"type": "block_screen", "time": 3.6}, 
    {"type": "await_step", "dialogue": "step_5", "create_arrow": "battle_continue"}, 
    {"type": "block_screen", "time": 3.5}, 
    {"type": "await_step", "create_arrow": "level_continue"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "block_screen", "dialogue": "step_6", "create_arrow": "player_level"}, 
    {"type": "block_screen", "time": 0.6}, 
    {"type": "limit_input", "name": "click_train", "dialogue": "step_7"}, 
    {"type": "block_screen", "time": 1.0}, 
    {"type": "limit_input", "name": "click_train_miscrit", "dialogue": "step_8"}, 
    {"type": "block_screen", "time": 2.5}, 
    {"type": "limit_input", "name": "train_miscrit_plat", "dialogue": "step_9"}, 
    {"type": "block_screen", "time": 1.8}, 
    {"type": "await_step", "dialogue": "step_10", "create_arrow": "train_continue"}, 
    {"type": "block_screen", "time": 1.5}, 
    {"type": "limit_input", "name": "enchant_ability", "dialogue": "step_11"}, 
    {"type": "block_screen", "time": 1.0}, 
    {"type": "limit_input", "name": "enchant_with_gold"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "block_screen", "dialogue": "step_12"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "block_screen", "dialogue": "step_13", "create_arrow": "stats"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "block_screen", "dialogue": "step_14", "create_arrow": "star"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "block_screen", "dialogue": "step_15", "create_arrow": "rarity"}, 
    {"type": "block_screen", "time": 0.5}, 
    {"type": "close_train"}, 
    {"type": "block_screen", "time": 1.0}, 
    {"type": "block_screen", "dialogue": "step_16"}, 
    {"type": "block_screen", "time": 0.2}, 
]


func _ready() -> void :
    WorldManager.acquire_move_lock()
    Ui.settings.visible = false
    click_to_play_animator.play("enter")
    SoundManager.play_custom_main("title_screen")
    SoundManager.mute_bus("World", true)
    await click_to_play_animator.animation_finished
    click_to_play_animator.play("idle")
    for tutorial in tutorial_data:

        clear_arrows()
        if %dialogue.get_child_count() != 0:
            var dialogue_node = %dialogue.get_child(0)
            dialogue_node.exit()
        if "dialogue" in tutorial:
            var node = DIALOGUE_NODE.instantiate()
            %dialogue.add_child(node)
            node.spawn_continue(tutorial["dialogue"])
        if "create_arrow" in tutorial:
            create_arrow(tutorial["create_arrow"])
        match tutorial["type"]:
            "block_screen":
                block_screen.visible = true
                if "time" in tutorial:
                    await get_tree().create_timer(tutorial["time"]).timeout
                else:
                    await step_finished
                block_screen.visible = false
            "limit_input":
                var node = (
                    load("res://scenes/tutorial/step_scenes/step_%s.tscn" % [tutorial["name"]])
                    .instantiate()
                )
                for child in node.get_children():
                    if child is ColorRect:
                        child.color.a = 0
                self.add_child(node)
                self.move_child(node, 1)
                await step_finished
                node.queue_free()
            "await_step":
                await step_finished
            "acquire_move_lock":
                WorldManager.acquire_move_lock()
            "release_move_lock":
                WorldManager.release_move_lock()
            "close_train":

                WorldManager.player.rotate_player("l")
                WorldManager.player.change_side("back")
                var train_node = Ui.get_node_or_null("Train")
                if train_node:
                    train_node._on_exit_pressed()
                pass
            "make_ui_visible":

                Settings.add_setting("ui", true)
            "setup_player":
                Ui.change_ui_visibility(false)
                WorldManager.player.teleport(Vector2(58, 24))
                WorldManager.player.get_node("%Camera2D").position = Vector2(-500, 250)
                WorldManager.spawn_player("none", {"points": {"none": {"x": "l", "y": "front"}}, "base_footstep": "grass"})
            "intro_click":
                await %click_to_play.pressed
                click_to_play_animator.stop()
                click_to_play_animator.play("exit")
                await get_tree().create_timer(1.2).timeout
            "intro_exit_final":
                click_to_play_animator.play("exit_final")

                SoundManager.play_current_main()
                SoundManager.mute_bus("World", Settings.settings.get("sfx", false))
            "intro":
                WorldManager.player.animate_camera(4.0)
                await get_tree().create_timer(1.0).timeout
                var forest_guard = (
                    load("res://scenes/world/movable_npc/forest_guard.tscn").instantiate()
                )
                WorldManager.location_node.npc.add_child(forest_guard)
                forest_guard.ignore_nav = true
                forest_guard.teleport(Vector2(-887, 715))
                forest_guard.play_targets([Vector2(-84, 193), Vector2(-97, 5), Vector2(-42, 28)])
                await forest_guard.finished_path
            "add_first_miscrit_flue":
                var node = load("res://scenes/popup/first_miscrit.tscn").instantiate()
                UiManager.add_node_to_ui(node)
                var our_first_miscrit = Server.Player.miscrits.values()[0]
                node.setup(our_first_miscrit)
            "spawn_outfit":
                var avatar: Level = load("res://scenes/level/level.tscn").instantiate()
                self.add_child(avatar)
                avatar.enable_tutorial()


    var guard_path: Array[Vector2] = [Vector2(-96, 77), Vector2(-65, 197), Vector2(-870, 576)]
    var forest_guard = WorldManager.location_node.get_node("npc/forest_guard_movable")
    forest_guard.play_targets(guard_path)

    await get_tree().create_timer(2.0).timeout
    WorldManager.player.change_side("front")
    await get_tree().create_timer(2.0).timeout
    WorldManager.release_move_lock()
    Server.Player.tutorial = false
    forest_guard.queue_free()
    Ui.settings.visible = true
    self.queue_free()


func exit_dialogue_once_finished(dialogue_node):
    await dialogue_node.get_node("%AnimationPlayer").animation_finished
    dialogue_node.exit()


func finish_step():
    step_finished.emit()


func _on_button_pressed() -> void :
    finish_step()
    pass


var alive_arrows = []


func clear_arrows():
    for arrow_id in alive_arrows.size():
        alive_arrows.pop_at(arrow_id).queue_free()
    var anchored_arrow = get_node_or_null("arrow_anchored")
    if anchored_arrow:
        anchored_arrow.queue_free()


func create_arrow(step):

    clear_arrows()
    var node = load("res://scenes/tutorial/arrows/%s.tscn" % [step]).instantiate()
    self.add_child(node)
