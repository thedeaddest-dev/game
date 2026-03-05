@tool
@icon("res://addons/label_font_auto_sizer/icon.svg")
extends Label
class_name LabelAutoSizer



@export_range(1, 192, 1, "or_greater", "suffix:px") var _max_size: int = 64:
    set(value):
        if value > _min_size:
            _max_size = value
        else:
            _max_size = _min_size
        if is_node_ready():
            call_deferred(_check_line_count.get_method())

@export_range(1, 192, 1, "or_greater", "suffix:px") var _min_size: int = 1:
    set(value):
        if value < _max_size:
            _min_size = value
        else:
            _min_size = _max_size
        if is_node_ready():
            call_deferred(_check_line_count.get_method())
@export var _lock_size_in_editor: bool = false:
    set(value):
        _lock_size_in_editor = value
        if value == false:
            call_deferred(_check_line_count.get_method())



@export_storage var _current_font_size: int
@export_storage var _last_size_state: LABEL_SIZE_STATE = LABEL_SIZE_STATE.IDLE
@export_storage var _size_just_modified_by_autosizer: bool = false
@export_storage var _editor_defaults_set: bool = false
var _label_settings_just_duplicated: bool = false
enum LABEL_SIZE_STATE{JUST_SHRUNK, IDLE, JUST_ENLARGED}





func _ready() -> void :
    if !_editor_defaults_set:
        call_deferred(_set_editor_defaults.get_method())
    if Engine.is_editor_hint():
        call_deferred(_connect_signals.get_method())
    else:
        call_deferred(_check_line_count.get_method())
    LabelFontAutoSizeManager.register_label(self)




func _on_font_resource_changed() -> void :
    if _size_just_modified_by_autosizer:
        _size_just_modified_by_autosizer = false
    else:
        _apply_font_size(_current_font_size)



func _on_label_rect_resized() -> void :
    if !_editor_defaults_set:
        return
    call_deferred(_check_line_count.get_method())




func _on_locale_changed() -> void :
    call_deferred(_check_line_count.get_method())



func _exit_tree() -> void :
    LabelFontAutoSizeManager.erase_label(self)







func _connect_signals() -> void :
    if label_settings != null:
        if !label_settings.changed.is_connected(_on_font_resource_changed):
            label_settings.changed.connect(_on_font_resource_changed)
    if !theme_changed.is_connected(_on_font_resource_changed):
        theme_changed.connect(_on_font_resource_changed)
    if !resized.is_connected(_on_label_rect_resized):
        resized.connect(_on_label_rect_resized)






func _set(property: StringName, value: Variant) -> bool:
    match property:
        "text":
            text = value
            call_deferred(_check_line_count.get_method())
            return true
        "label_settings":
            if _label_settings_just_duplicated:
                _label_settings_just_duplicated = false
                return true
            else:
                if value != null:
                    label_settings = value
                    _label_settings_just_duplicated = true
                    label_settings = label_settings.duplicate()
                    if !label_settings.changed.is_connected(_on_font_resource_changed):
                        label_settings.changed.connect(_on_font_resource_changed)
                    _apply_font_size(_current_font_size)
                else:
                    label_settings = null
                _apply_font_size(_current_font_size)
            return true
        _:
            return false




func _check_font_size() -> void :
    if label_settings != null:
        _current_font_size = label_settings.font_size
    elif get("theme_override_font_sizes/font_size") != null:
        _current_font_size = get("theme_override_font_sizes/font_size")
    elif get_theme_font_size("font_size") != null:
        _current_font_size = get_theme_font_size("font_size")




func _check_line_count() -> void :
    if Engine.is_editor_hint() and _lock_size_in_editor:
        return

    if _current_font_size > _max_size and _current_font_size > _min_size:
        _shrink_font()
        return
    elif get_line_count() > get_visible_line_count() and _current_font_size > _min_size:
        _shrink_font()
        return

    if _current_font_size < _max_size and _current_font_size < _min_size:
        _enlarge_font()
        return
    elif get_line_count() == get_visible_line_count() and _current_font_size < _max_size:
        _enlarge_font()
        return
    _last_size_state = LABEL_SIZE_STATE.IDLE



func _shrink_font():
    _apply_font_size(_current_font_size - 1)
    if _last_size_state == LABEL_SIZE_STATE.JUST_ENLARGED:
        _last_size_state = LABEL_SIZE_STATE.IDLE
    else:
        _last_size_state = LABEL_SIZE_STATE.JUST_SHRUNK
        _check_line_count()



func _enlarge_font():
    _apply_font_size(_current_font_size + 1)
    if _last_size_state == LABEL_SIZE_STATE.JUST_SHRUNK:
        if get_line_count() > get_visible_line_count():
            _last_size_state = LABEL_SIZE_STATE.JUST_ENLARGED
            _shrink_font()
        else:
            _last_size_state = LABEL_SIZE_STATE.IDLE
    else:
        _last_size_state = LABEL_SIZE_STATE.JUST_ENLARGED
        _check_line_count()



func _apply_font_size(new_size: int) -> void :
    _size_just_modified_by_autosizer = true
    if label_settings != null:
        label_settings.font_size = new_size
    else:
        set("theme_override_font_sizes/font_size", new_size)
    _current_font_size = new_size







func _set_editor_defaults() -> void :
    _editor_defaults_set = true
    clip_text = true
    autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    if label_settings != null:
        label_settings = label_settings.duplicate()
        label_settings.changed.connect(_on_font_resource_changed)
    _check_font_size()
    _connect_signals()
    set_deferred("_max_size", _current_font_size)





func set_text(new_text: String) -> void :
    text = new_text
    call_deferred(_check_line_count.get_method())
