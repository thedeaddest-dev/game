extends Control
class_name HammerStat

var miscrit: PlayerMiscrit
var stat: String = "hp"
var idx: int = 0
var selected: String
var colors = {1: Color.RED, 2: Color.WHITE, 3: Color.GREEN}

signal _on_stat_change(stat: String)

func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    set_stat()

func set_stat():
    stat = Constants.stat_keys[idx]
    selected = stat
    %stat.text = Constants.stat_names[stat]
    %value.text = "%d" % miscrit.stats[stat]
    %stat_icon.texture = load("res://assets/scenes/common/stats/large/%s.png" % stat)
    var rating = miscrit.get(stat)
    %value.add_theme_color_override("font_color", colors[rating])
    _on_stat_change.emit(stat)


func _on_up_pressed() -> void :
    idx = (idx - 1) % 6
    set_stat()

func _on_down_pressed() -> void :
    idx = (idx + 1) % 6
    set_stat()
