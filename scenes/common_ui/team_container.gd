extends Button
class_name TeamContainer

var miscrit: PlayerMiscrit
var normal_modulate = Color(1, 1, 1)
var hover_modulate = Color(1.2, 1.2, 1.2)

@export var disable_train: bool = false


func _ready():
    modulate = normal_modulate
    connect("mouse_entered", _on_mouse_entered)
    connect("mouse_exited", _on_mouse_exited)


func update(_miscrit: PlayerMiscrit):
    %name.text = _miscrit.get_name()
    %name.update()
    %xp_bar.update(_miscrit)
    %hp_bar.update(_miscrit)
    %miscrit_avatar.setup(_miscrit, true)
    %element_icon.element = _miscrit.metadata.element
    %element_icon.update()
    miscrit = _miscrit
    %train_button.mouse_filter = MOUSE_FILTER_IGNORE if disable_train else MOUSE_FILTER_STOP
    %train_button.mouse_default_cursor_shape = (
        Control.CURSOR_CAN_DROP if disable_train else Control.CURSOR_POINTING_HAND
    )


func _on_mouse_entered():
    SoundManager.play_once("ui/button_roll")
    modulate = hover_modulate


func _on_mouse_exited():
    modulate = normal_modulate


func _on_button_down() -> void :
    SoundManager.play_once("ui/button_click")


func _on_train_button_mouse_entered() -> void :
    if not disable_train:
        UiManager.spawn_tooltip(tr("GCLICK_TO_TRAIN"))


func _on_train_button_mouse_exited() -> void :
    if not disable_train:
        UiManager.delete_tooltip()


func _on_train_button_pressed() -> void :
    if disable_train:
        return
    UiManager.delete_tooltip()
    var train: Train = load("res://scenes/train/train.tscn").instantiate()
    train.miscrit_id = miscrit.id
    UiManager.add_node_to_ui(train)
