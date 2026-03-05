extends Control
class_name RebonusStat

@export var stat: String
@export var stats: Array

signal on_toggle(stat: String, on: bool)

var selected_bg = load("res://assets/scenes/manage/miscritselected.png")
var unselected_bg = load("res://assets/scenes/manage/miscritunselected.png")

func _ready() -> void :
    %touch.visible = OS.has_feature("mobile")

func setup(miscrit: PlayerMiscrit):
    %stat_icon.texture = load("res://assets/scenes/common/stats/large/%s.png" % stat)
    %stat.text = Utils.tr(Constants.stat_names[stat])
    %value.text = "%d" % miscrit.get("%s_bonus" % stat)


func _on_checkbox_toggled(toggled_on: bool) -> void :
    if toggled_on:
        %bg.texture = selected_bg
        %stat.add_theme_color_override("font_color", Color("#1D3347"))
    else:
        %bg.texture = unselected_bg
        %stat.add_theme_color_override("font_color", Color("#97a6b9"))

    on_toggle.emit(stat, toggled_on)


func _on_touch_pressed() -> void :
    if %checkbox.disabled:
        return
    %checkbox.button_pressed = ! %checkbox.button_pressed

func disable(on: bool):
    if ! %checkbox.button_pressed:
        %checkbox.disabled = !on
