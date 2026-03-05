extends PopupMain
class_name AddFriend

var regex = RegEx.new()


func _ready() -> void :
    regex.compile("^[a-zA-Z0-9_]*$")
    %username.text = Server.Player.username
    super._ready()
    %add.disable()
    _on_username_input_text_changed("")


func _on_username_input_text_changed(text: String) -> void :
    if %username_input.text.length() == 0:
        %add.disable()
    else:
        %add.enable()

    var cursor_pos = %username_input.caret_column
    var valid = ""
    var offset = 0

    for i in text.length():
        if regex.search(text[i]):
            valid += text[i]
        elif i < cursor_pos:
            offset += 1

    %username_input.text = valid
    %username_input.caret_column = cursor_pos - offset


func _on_exit_pressed() -> void :
    super._on_exit_pressed()


func _on_add_pressed() -> void :
    %add.toggle_loading()
    UiManager.block_all_inputs("friend")
    var res = await Server.add_friend( %username_input.text.to_lower())
    if res != 0:
        %add.toggle_loading()
        await Main.show_popup(tr("UADD_FRIEND_FAILED"))
    else:
        super._on_exit_pressed()
        await Main.show_popup(tr("UADD_FRIEND_SUCCESS"), tr("GSUCCESS"))
    UiManager.release_inputs_block("friend")
