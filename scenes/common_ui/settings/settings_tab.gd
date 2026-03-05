@tool

extends Control
class_name SettingsTab

@export var setting: String
@export var selected: bool = false

func _ready():
    %name.text = setting

func setup():
    $selected_bg.visible = selected
