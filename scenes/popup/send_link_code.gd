extends PopupMain
class_name SendLinkCode

var email: String

signal on_link(email: String)

func _ready():
    super._ready()
    %confirm.disable()

func setup(_email: String):
    email = _email

    var res = await Server.rpc_call("send_link_email", {"email": email})
    var data = res.get("data", {})
    if not data["success"]:
        _on_close_pressed()
        if data.get("invalid", false):
            Main.show_popup(tr("USEND_CODE_INVALID_EMAIL"))
        elif data.get("exists", false):
            Main.show_popup("Provided email is already linked to another account")
        else:
            Main.show_popup("There was an error attempting to link your email")
    else:
        %loading.visible = false

func _on_confirm_pressed():
    if %password_input.text.length() < 8:
        return Main.show_popup(tr("USEND_CODE_ERROR_SHORT_PASSWORD"))
    elif %password_input.text != %confirm_password_input.text:
        return Main.show_popup(tr("USEND_CODE_ERROR_PASSWORD_DONT_MATCH"))

    %confirm.toggle_loading()
    var payload = {"email": email, "code": %input.text, "password": %password_input.text}
    var res = await Server.rpc_call("link_email", payload)
    var data = res.get("data", {"success": true})
    if not data.get("success", false):
        %confirm.toggle_loading()
        if data.get("invalid", false):
            Main.show_popup(tr("USEND_CODE_CODE_INVALID"))
        elif data.get("expired", false):
            Main.show_popup(tr("USEND_CODE_CODE_EXPIRED"))
        else:
            Main.show_popup("There was an error attempting to link your email")
    else:
        on_link.emit(email)
        super._on_exit_pressed()

func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_input_text_changed(new_text: String) -> void :
    %input.text = new_text.to_upper()
    %input.caret_column = new_text.length()
    if new_text.length() == 6:
        %confirm.enable()
    else:
        %confirm.disable()
