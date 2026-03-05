extends Control
class_name FilterChoice

@export var type: String
@export var val: String

signal on_toggle(type: String, val: String, on: bool)

func _ready():
    %type.text = tr("UFILTERS_TYPE_%s" % type) + ":"

    if type == "Rating":
        if val == "B+":
            %value.text = tr("UFILTERS_TYPE_RATING_VAL_B+")
        else:
            %value.text = val
    else:
        %value.text = tr("UFILTERS_TYPE_SPEED_VAL_%s" % val)

    if type == "Speed":
        if val == "Red":
            %value.add_theme_color_override("font_color", Color("#FA5651"))
            %value.add_theme_color_override("font_outline_color", Color("#341520"))
        elif val == "Green":
            %value.add_theme_color_override("font_color", Color("#01FD03"))
            %value.add_theme_color_override("font_outline_color", Color("#124537"))

    if type == "Rating":
        if val == "S+":
            %value.add_theme_color_override("font_color", Color("#CE4C03"))
            %value.add_theme_color_override("font_outline_color", Color("#671900"))
        elif val == "B+":
            %value.add_theme_color_override("font_color", Color("#01FD03"))
            %value.add_theme_color_override("font_outline_color", Color("#124537"))


func _on_checkbox_toggled(toggled_on: bool) -> void :
    on_toggle.emit(type, val, toggled_on)

func toggle_off():
    %checkbox.button_pressed = false
