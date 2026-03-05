extends AnimatedSprite2D

func _ready():
    var total_frames: int = sprite_frames.get_frame_count(animation)
    var random_frame: int = randi() % total_frames
    frame = random_frame
    set_process(false)
    set_physics_process(false)
    set_process_internal(false)
    set_physics_process_internal(false)
    set_process_shortcut_input(false)
    set_process_unhandled_input(false)
    set_process_unhandled_key_input(false)
    set_process_input(false)
    if randf() >= 0.5:
        await Utils.sleep(randf() * 2)
    play()
