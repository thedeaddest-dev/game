extends Node2D
var children: Array
var child_count: int

func _ready() -> void :
    children = get_children()
    child_count = get_child_count()
    var timer: Timer = Timer.new()
    add_child(timer)
    timer.wait_time = 0.75
    timer.timeout.connect(play_random_hand)
    timer.start()


func play_random_hand():
    var hand = children[randi_range(0, child_count - 1)]
    hand.play()
