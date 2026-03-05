extends VBoxContainer

@export var idx = 0
var miscrit: PlayerMiscrit

func _ready():
    for node in [ %up, %down]:
        node.pressed.connect(_on_changer_pressed.bind(node.name))


func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    set_stat()

func _on_changer_pressed(direction: String):
    if direction == "up":
        idx = (idx - 1) % 6
    else:
        idx = (idx + 1) % 6

    set_stat()

func set_stat():
    var key = Constants.stat_keys[idx]
    %icon.texture = load("res://assets/scenes/common/stats/large/%s.png" % key)
    %stat.text = Constants.stat_names[key]
    %value.text = "Bonus: %d" % miscrit.get("%s_bonus" % key)
