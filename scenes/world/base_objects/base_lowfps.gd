extends Node
@export_node_path var expensive_node_name: NodePath
@export_file var cheap_node_path: String

var timer_node: Timer
var fps_array: Array = []

func _ready() -> void :
    timer_node = Timer.new()
    add_child(timer_node)
    timer_node.wait_time = 1.0
    timer_node.start()
    timer_node.timeout.connect(check)

func check():
    if fps_array.size() >= 4:
        fps_array.pop_front()
    var fps: int = Engine.get_frames_per_second()
    fps_array.append(fps)
    if fps_array.size() == 4:
        var average_fps: float = get_average_fps()
        if average_fps <= 45:
            execute()

func execute():
    timer_node.queue_free()
    get_node(expensive_node_name).queue_free()
    add_child(load(cheap_node_path).instantiate())

func get_average_fps():
    var sum: float = 0
    var size: int = fps_array.size()
    for fps in fps_array:
        sum += fps
    return sum / size
