extends Node2D

func _ready() -> void :
    if randf() < 0.1:
        var count: = get_child_count()
        if count == 0:
            return
        var random: = randi_range(0, count - 1)
        for i in count:
            get_child(i).visible = (i == random)
