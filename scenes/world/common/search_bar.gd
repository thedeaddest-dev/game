extends TextureProgressBar

signal finished

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _on_animation_player_animation_finished(_anim_name: StringName) -> void :
    finished.emit()
    self.queue_free()
