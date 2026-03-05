extends AnimatedSprite2D

var timer: Timer

func _ready() -> void :
    timer = Timer.new()
    add_child(timer)
    timer.timeout.connect(decide)
    decide()

func decide():
    timer.stop()

    if randi_range(0, 6) == 0:
        self.play("haunted_bed01_eyes_blink_in")
        await animation_finished
        await Utils.sleep(randf_range(0.5, 2.0))
        self.play("haunted_bed01_eyes_blink_out")
        await animation_finished
    else:
        self.play("haunted_bed01_eyes_blink")
        await animation_finished

    timer.wait_time = get_wait_time()
    timer.start()

func get_wait_time():
    return randf_range(0.3, 3.0)
