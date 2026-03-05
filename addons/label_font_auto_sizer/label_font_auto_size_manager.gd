@tool
extends Node
class_name LabelFontAutoSizeManager


static var _active_labels: Array[Control]




static func register_label(label: Control) -> void :
    _active_labels.append(label)


static func erase_label(label: Control) -> void :
    _active_labels.erase(label)





static func locale_chaged() -> void :
    for label: Control in _active_labels:
        label._on_locale_changed()
