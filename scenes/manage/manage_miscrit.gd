extends Control
class_name ManageMiscrit

var miscrit: PlayerMiscrit

var unselected_bg = load("res://assets/scenes/manage/miscritunselected.png")
var unselected_inner = load("res://assets/scenes/manage/miscritunselectedinner.png")
var selected_bg = load("res://assets/scenes/manage/miscritselected.png")
var selected_inner = load("res://assets/scenes/manage/miscritselectedinner.png")

signal on_select(id: int, on: bool)

func setup(_miscrit: PlayerMiscrit, selected: bool):
    miscrit = _miscrit

    %avatar.texture = null
    HttpService.load_miscrit( %avatar, "texture", miscrit.metadata, miscrit.get_evo(), "avatars")

    %fav.visible = miscrit.fav
    %name.text = miscrit.get_name()
    %name.update()

    %element.element = miscrit.metadata.element
    %element.update()

    %rating.setup(miscrit)
    %level_value.text = "%d" % miscrit.level

    %xp_bar.setup(miscrit)
    %checkbox.button_pressed = selected
    %touch.visible = OS.has_feature("mobile")
    update_state(selected)

func update_state(selected: bool):
    %bg.texture = selected_bg if selected else unselected_bg
    %innerbg.texture = selected_inner if selected else unselected_inner

func _on_checkbox_toggled(toggled_on: bool) -> void :
    update_state(toggled_on)
    on_select.emit(miscrit.id, toggled_on)


func _on_miscritbg_mouse_entered() -> void :
    %avatar.modulate = Color(1.2, 1.2, 1.2)
    UiManager.spawn_tooltip(tr("GCLICK_TO_TRAIN"))


func _on_miscritbg_mouse_exited() -> void :
    %avatar.modulate = Color(1.0, 1.0, 1.0)
    UiManager.delete_tooltip()


func _on_miscritbg_pressed() -> void :
    UiManager.delete_tooltip()
    var train: Train = load("res://scenes/train/train.tscn").instantiate()
    train.miscrit_id = miscrit.id
    train.filters = false
    UiManager.add_node_to_ui(train)


func _on_touch_pressed() -> void :
    %checkbox.button_pressed = ! %checkbox.button_pressed
