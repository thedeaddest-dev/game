extends AnimatedSprite2D

@onready var timer: Timer = $Timer

func _ready() -> void :
    timer.wait_time = randf_range(12, 24)
    timer.start()

func _on_timer_timeout() -> void :
    if Notifications.is_busy():
        return
    self.flip_h = randf() >= 0.5
    timer.wait_time = randf_range(12, 24)
    self.play()
    if randf() <= 0.5:
        SoundManager.play_once("world_sfx/scary%d" % randi_range(1, 12), "World")
    self.global_position = WorldManager.player.global_position + Vector2(randf_range(-666, 666), randf_range(-666, 666))
