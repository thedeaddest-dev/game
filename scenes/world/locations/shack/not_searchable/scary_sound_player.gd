extends AudioStreamPlayer2D

@onready var timer: Timer = $Timer

func _ready() -> void :
    timer.wait_time = randf_range(9, 18)
    timer.start()

func _on_timer_timeout() -> void :
    if Notifications.is_busy():
        return
    timer.wait_time = randf_range(9, 18)
    self.stream = load("res://assets/sounds/world_sfx/scary%d.mp3" % randi_range(1, 12))
    self.global_position = WorldManager.player.global_position + Vector2(randf_range(-666, 666), randf_range(-666, 666))
    self.play()
