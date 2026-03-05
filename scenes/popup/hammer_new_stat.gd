extends Control
class_name HammerNewStat

const colors = {1: Color.RED, 2: Color.WHITE, 3: Color.GREEN}
const color_names = {1: "Red", 2: "White", 3: "Green"}

var miscrit: PlayerMiscrit
var available: Array = []
var stat: String
var idx: int = 0
var selected: int

func setup(_miscrit: PlayerMiscrit, _stat: String):
    miscrit = _miscrit
    stat = _stat
    var color = miscrit.get(stat)

    available = []
    for c in [1, 2, 3]:
        if c == color:
            continue
        available.append(c)

    set_stat()


func set_stat():
    var rating = available[idx]
    selected = rating
    %color.text = color_names[rating]
    %value.text = "%d" % miscrit.get_stat_by_color(stat, rating)
    %value.add_theme_color_override("font_color", colors[rating])
    %color.add_theme_color_override("font_color", colors[rating])


func _on_up_pressed() -> void :
    idx = (idx + 1) % 2
    set_stat()

func _on_down_pressed() -> void :
    idx = (idx + 1) % 2
    set_stat()
