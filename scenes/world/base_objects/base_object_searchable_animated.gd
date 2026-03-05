extends base_searchable_object


func _ready() -> void :
    super._ready()
    var sprite = get_node("Sprite2D")
    sprite.frame = randi_range(0, sprite.sprite_frames.get_frame_count(sprite.animation))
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
        sprite.play()
