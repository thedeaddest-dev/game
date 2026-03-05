extends PopupMain
class_name ForgotPassword

@export var link: bool = false

signal on_email_entered(email: String)

func _ready():
    if link:
        %title_text.text = "Link Email"
    super._ready()
    %confirm.disable()

func _on_input_text_changed(new_text: String) -> void :
    %input.text = new_text
    %input.caret_column = new_text.length()
    if new_text.contains("@") and new_text.contains("."):
        %confirm.enable()
    else:
        %confirm.disable()


func _on_confirm_pressed() -> void :
    on_email_entered.emit( %input.text)
    super._on_exit_pressed()


func _on_close_button_pressed() -> void :
    super._on_exit_pressed()
