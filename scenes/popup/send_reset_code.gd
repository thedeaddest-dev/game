extends PopupMain
class_name SendResetCode

var email: String

signal on_reset(password: String)

func _ready():
    super._ready()
    %confirm.disable()

func setup(_email: String):
    email = _email

    var res = await Utils.get_http(Server.API_URL + "/account/sendReset", JSON.stringify({"email": email}))
    var response = {"success": false}
    if res:
        response = JSON.parse_string(res.get_string_from_utf8())

    if not response["success"]:
        _on_close_pressed()
        if response.get("invalid", false):
            Main.show_popup(tr("USEND_CODE_INVALID_EMAIL"))
        else:
            Main.show_popup(tr("USEND_CODE_ERROR_PASSWORD"))
    else:
        %loading.visible = false

func _on_confirm_pressed():
    if %password_input.text.length() < 8:
        return Main.show_popup(tr("USEND_CODE_ERROR_SHORT_PASSWORD"))
    elif %password_input.text != %confirm_password_input.text:
        return Main.show_popup(tr("USEND_CODE_ERROR_PASSWORD_DONT_MATCH"))

    %confirm.toggle_loading()
    var payload = JSON.stringify({"email": email, "code": %input.text, "password": %password_input.text})
    var res = await Utils.get_http(Server.API_URL + "/account/reset", payload)
    var response = JSON.parse_string(res.get_string_from_utf8())
    if not response["success"]:
        _on_close_pressed()
        if response.get("invalid", false):
            Main.show_popup(tr("USEND_CODE_CODE_INVALID"))
        elif response.get("expired", false):
            Main.show_popup(tr("USEND_CODE_CODE_EXPIRED"))
        else:
            Main.show_popup(tr("USEND_CODE_ERROR_PASSWORD_CONFIRM"))
    else:
        Main.show_popup(tr("USEND_CODE_SUCCESS_PASSWORD_CONFIRM"), "Success")
        on_reset.emit( %password_input.text)
        _on_close_pressed()


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_input_text_changed(new_text: String) -> void :
    %input.text = new_text.to_upper()
    %input.caret_column = new_text.length()
    if new_text.length() == 6:
        %confirm.enable()
    else:
        %confirm.disable()
