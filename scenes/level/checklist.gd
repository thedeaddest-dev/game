extends Control
class_name Checklist

@onready var evos = %evos
@onready var container = %ScrollContainer

var done: bool = false
var curr_done: int = 215
var curr_count: int = 0


func _ready():
    %rank.text = str(Server.Player.level)
    %rank.update()


func get_max_evo(miscrit: Miscrit):
    var count = -1
    for i in miscrit.captured_evos:
        if i:
            count += 1
    return count


func add_miscrits(count: int):
    for i in range(curr_count, curr_count + count):
        if i == Server.Miscrits.size():
            break
        var checklist_box: ChecklistBox = (
            load("res://scenes/level/checklist_box.tscn").instantiate()
        )
        evos.add_child(checklist_box)
        var miscrit = Server.Miscrits[i]
        checklist_box.setup(miscrit, get_max_evo(miscrit))
        curr_count += 1


func setup():
    if done:
        return
    add_miscrits(10)
    done = true


func _process(_delta: float):
    if not self.visible:
        return
    if curr_count == Server.Miscrits.size():
        return
    var scrollbar: VScrollBar = container.get_v_scroll_bar()
    if scrollbar.value > scrollbar.max_value - 250:
        add_miscrits(10)


func _on_close_pressed() -> void :
    owner.on_close()
