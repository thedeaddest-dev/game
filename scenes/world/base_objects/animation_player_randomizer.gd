extends AnimationPlayer

@export var anim_name: String

func _ready() -> void :
    if anim_name:
        self.play(anim_name)
        self.seek_animation()
    set_process(false)
    set_physics_process(false)
    set_process_internal(false)
    set_physics_process_internal(false)
    set_process_shortcut_input(false)
    set_process_unhandled_input(false)
    set_process_unhandled_key_input(false)
    set_process_input(false)


func seek_animation():
    var animation_length = self.get_animation(self.current_animation).length
    var random_time = randf() * animation_length
    self.seek(random_time, true)
