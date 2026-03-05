extends AnimationPlayer


func _on_animation_finished(anim_name: StringName) -> void :
    if anim_name == "idle":
        self.play("idle")
