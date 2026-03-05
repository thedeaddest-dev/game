extends TextureRect
class_name StatRating

const stat_map = {1: "weak", 2: "neutral", 3: "strong"}
const tooltip_map = {1: "STAR_TOOLTIP_WEAK", 2: "STAR_TOOLTIP_AVERAGE", 3: "STAR_TOOLTIP_EXCELLENT"}

var stat: int


func show_tooltip():
    UiManager.spawn_tooltip(tooltip_map[stat])


func hide_tooltip():
    UiManager.delete_tooltip()


func setup(_stat: int):
    stat = _stat
    texture = load("res://assets/scenes/common/%s_stat.png" % stat_map[stat])
