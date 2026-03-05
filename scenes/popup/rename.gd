extends PopupMain
class_name RenamePopup

var miscrit: PlayerMiscrit
var regex = RegEx.new()


func _ready() -> void :
    regex.compile("^[a-zA-Z0-9 _]*$")
    super._ready()


func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    %input.text = miscrit.get_name()


func _on_input_text_changed(text: String) -> void :
    %save.disabled = %input.text.length() == 0
    %save.modulate.a = 0.5 if %save.disabled else 1.0

    var cursor_pos = %input.caret_column
    var valid = Utils.get_filtered_text(regex, text, cursor_pos)

    %input.text = valid[0]
    %input.caret_column = cursor_pos - valid[1]


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_save_pressed() -> void :
    UiManager.block_all_inputs("rename")
    %save.toggle_loading()
    var res = await Server.rpc_call(
        "rename_miscrit", {"miscritId": miscrit.id, "name": %input.text}, true
    )
    if not res["success"]:
        await Main.show_popup("Failed to rename Miscrit")
        %save.toggle_loading()
    else:
        Server.Player.rename(miscrit.id, %input.text)
        _on_close_pressed()
    UiManager.release_inputs_block("rename")
