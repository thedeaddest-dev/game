extends AnimatedSprite2D

@onready var timer: Timer = $Timer
@onready var animation_player: AnimationPlayer = $glow / AnimationPlayer

func _ready() -> void :
    timer.wait_time = randf_range(24, 48)
    timer.start()

func _on_timer_timeout() -> void :
    if Notifications.is_busy():
        return
    self.flip_h = randf() >= 0.5
    timer.wait_time = randf_range(24, 48)
    self.play()
    SoundManager.play_once("world_sfx/scary%d" % randi_range(1, 12), "World")
    self.global_position = WorldManager.player.global_position + Vector2(randf_range(-666, 666), randf_range(-666, 666))
    animation_player.play("in")
    pass


func _on_animation_finished() -> void :
    animation_player.play("out")
    pass
