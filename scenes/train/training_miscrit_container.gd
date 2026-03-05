extends DefaultTextureButton
class_name TrainingMiscritContainer

@export var non_team: bool = false
@export var selected: bool = false

var miscrit: PlayerMiscrit

var non_team_bg = preload("res://assets/scenes/train/TrainingMiscritPanelBGNonTeam.png")
var team_bg = preload("res://assets/scenes/train/TrainingMiscritPanelBGTeam.png")
var selected_bg = preload("res://assets/scenes/train/TrainingMiscritPanelBGSelected.png")


func set_bg():
    if selected:
        texture_normal = selected_bg
        %name.add_theme_color_override("font_color", Color.WHITE)
    else:
        %name.add_theme_color_override("font_color", Color("#263c53"))
        if non_team:
            texture_normal = non_team_bg
        else:
            texture_normal = team_bg


func _ready() -> void :
    no_flip = true
    set_bg()
    super._ready()


func select(_selected: bool):
    selected = _selected
    set_bg()


func update(_miscrit: PlayerMiscrit) -> void :
    set_bg()
    miscrit = _miscrit
    %xp_bar.update(miscrit)
    %miscrit_avatar.setup(miscrit, false)
    %element_icon.element = miscrit.metadata.element
    %element_icon.update()
    %name.text = miscrit.get_name()
    %name._check_line_count()


func _on_button_down():
    SoundManager.play_once("ui/button_click")
