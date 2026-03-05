extends PopupMain
class_name EnterUsername

signal on_username_entered(email: String)
var regex = RegEx.new()


func _ready():
    super._ready()
    regex.compile("^[a-z0-9_]+$")
    %confirm.disable()

func _on_input_text_changed(new_text: String) -> void :
    %input.text = new_text
    %input.caret_column = new_text.length()
    if new_text.length() > 3 and new_text.length() < 20:
        %confirm.enable()

func _on_confirm_pressed() -> void :
    var username = %input.text
    if !regex.search(username):
        Main.show_popup(tr("ULOGIN_REGISTERERROR_USERNAME_LOWERCASE"))
        return

    on_username_entered.emit( %input.text)
    super._on_exit_pressed()
