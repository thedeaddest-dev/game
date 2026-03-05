extends PopupMain
class_name SendCode

var email: String
var username: Variant
var code: String

signal on_verified(token: String)

func _ready():
    super._ready()
    %confirm.disable()

func setup(_email: String, _username: Variant):
    email = _email
    username = _username

    var endpoint = "/account/sendCode"
    var payload = {"email": email, "username": username}

    var res = await Utils.get_http(Server.API_URL + endpoint, JSON.stringify(payload))
    var response = {"success": false}
    if res:
        response = JSON.parse_string(res.get_string_from_utf8())

    if not response["success"]:
        _on_close_pressed()
        if response.get("invalid", false):
            Main.show_popup(tr("USEND_CODE_INVALID_EMAIL"))
        else:
            Main.show_popup(tr("USEND_CODE_ERROR_EMAIL"))
    else:
        %loading.visible = false

func _on_confirm_pressed() -> void :
    %confirm.toggle_loading()
    var payload = JSON.stringify({"email": email, "code": %input.text})
    var res = await Utils.get_http(Server.API_URL + "/account/verifyCode", payload)
    var response = JSON.parse_string(res.get_string_from_utf8())
    if not response["success"]:
        _on_close_pressed()
        if response.get("invalid", false):
            Main.show_popup(tr("USEND_CODE_CODE_INVALID"))
        elif response.get("expired", false):
            Main.show_popup(tr("USEND_CODE_CODE_EXPIRED"))
        else:
            Main.show_popup(tr("USEND_CODE_CODE_ERROR"))
    else:
        on_verified.emit(response["token"])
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
