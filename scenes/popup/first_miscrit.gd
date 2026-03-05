extends PopupMain
class_name FirstMiscrit

var regex = RegEx.new()
var miscrit: PlayerMiscrit = null


func _ready() -> void :
    regex.compile("^[a-zA-Z0-9 _]*$")
    super._ready()


func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    %miscrit.fix_offset()
    %element.texture = load(
        "res://assets/scenes/common/elements/large/%s.png" % [miscrit.metadata.element.to_lower()]
    )
    %name.text = miscrit.get_name()


func _on_name_text_changed(text: String) -> void :
    %okay.disabled = %name.text.length() == 0
    %okay.modulate.a = 0.5 if %okay.disabled else 1.0

    var cursor_pos = %name.caret_column
    var valid = Utils.get_filtered_text(regex, text, cursor_pos)

    %name.text = valid[0]
    %name.caret_column = cursor_pos - valid[1]


func _on_exit_pressed() -> void :
    if %name.text != miscrit.get_name():
        var res = await Server.rpc_call(
            "rename_miscrit", {"miscritId": miscrit.id, "name": %name.text}, true
        )
        Server.Player.rename(miscrit.id, %name.text)
    Ui.finish_tutorial_step()
    super._on_exit_pressed()


func _on_rename_pressed() -> void :
    %name.editable = true
    %name.caret_column = 4
    %name.grab_focus()
    %rename_button.visible = false
