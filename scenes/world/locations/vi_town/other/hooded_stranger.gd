extends Node2D

func _ready() -> void :
    Server.Player.achievements_loaded.connect(check_destroy.bind(false))
    LocalData.one_time_events_changed.connect(check_destroy.bind(false))
    check_destroy(true)

func check_destroy(at_ready: bool) -> void :
    var destroy: bool = false
    if "vi_intro_nox_talk" in LocalData.one_time_events:
        destroy = true
    elif "magicite_warden" in Server.Player.boss_achievements:
        destroy = true

    if destroy:
        if at_ready:
            self.queue_free()
        else:
            destroy_with_animation()

func destroy_with_animation() -> void :
    UiManager.block_all_inputs("vi_intro_nox_talk")
    WorldManager.acquire_move_lock()
    var npc_node = self.get_node("hooded_stranger")
    var animation: AnimationPlayer = npc_node.get_node("AnimationPlayer")
    animation.play("dissapear")
    await animation.animation_finished

    WorldManager.release_move_lock()
    UiManager.release_inputs_block("vi_intro_nox_talk")

    self.queue_free()
