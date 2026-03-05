@tool
extends Label
class_name AutoLabel

@export var autosize_on: bool = true
@export var use_default_font_size: bool = true
@export var font_size_override: int = -1
@export var font_size_min: int = 8
@export var font_size_max: int = 100
@export var font_size_width_percent: float = 0.9
@export var alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
@export var max_lines: int = 1
@export var label_width: float = -1
@export var max_height: float = 0
@export var font_type: Font

var _current_font_size: int
var _default_font_size: int


func _ready():
    resized.connect(_on_resized)
    _initialize_default_font_size()
    _update_font_size()


func _initialize_default_font_size():
    _default_font_size = get_theme_font_size("font_size")
    if use_default_font_size:
        font_size_max = _default_font_size


func _on_resized():
    _update_font_size()


func _update_font_size():
    if not autosize_on:
        return

    if font_size_override >= 0:
        _current_font_size = font_size_override
    else:
        _current_font_size = _calculate_best_font_size()

    add_theme_font_size_override("font_size", _current_font_size)


func _calculate_best_font_size() -> int:
    var available_width = size.x * font_size_width_percent
    var available_height = max_height if max_height else size.y
    available_width = label_width if label_width != -1 else available_width

    var font = font_type if font_type else get_theme_font("font")
    var font_size = font_size_max

    var text_size = 0
    while font_size > font_size_min:
        if max_lines == 1:
            text_size = font.get_string_size(text, alignment, label_width, font_size)
        else:
            text_size = font.get_multiline_string_size(
                text, alignment, label_width, font_size, max_lines
            )
        if text_size.x <= available_width and text_size.y <= available_height:
            break

        font_size -= 1

    return int(max(font_size_min, min(font_size_max, font_size)))
