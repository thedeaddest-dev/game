extends HBoxContainer
class_name RegisterPanel

@onready var username_line: LineEdit = %username_input
@onready var email_line: LineEdit = %register_email_input
@onready var password_line: LineEdit = %register_password_input
@onready var error: NinePatchRect = %register_error
@onready var error_text: Label = %register_error_text
@onready var steam_error: NinePatchRect = %steam_error
@onready var steam_error_text: Label = %steam_error_text
@onready var play = %register_button

var play_games_sign_in_client

var regex = RegEx.new()
var tokens: Dictionary = {}


func _ready() -> void :
    if Google.connected:
        play_games_sign_in_client = PlayGamesSignInClient.new()
        add_child(play_games_sign_in_client)
    regex.compile("^[a-z0-9_]+$")


func _on_sign_in_switch_pressed() -> void :
    owner.switch()


func get_error_message(code: int) -> String:
    match code:
        1, 500:
            return tr("ULOGIN_REGISTERERROR_INTERNAL_ERROR")
        2, 13:
            return tr("ULOGIN_REGISTERERROR_SERVER_UNAVAILABLE")
        163:
            return "Error authenticating to Steam"
        70:
            return tr("ULOGIN_REGISTERERROR_USERNAME_NOT_ALLOWED")
        400:
            return tr("ULOGIN_REGISTERERROR_INVALID_EMAIL_ADDRESS")
        69, 401:
            return tr("ULOGIN_REGISTERERROR_ACCOUNT_ALREADY_EXISTS")
        404:
            return tr("ULOGIN_REGISTERERROR_ACCOUNT_NOT_FOUND")
        409:
            return tr("ULOGIN_REGISTERERROR_USERNAME_ALREADY_EXISTS")
        _:
            return tr("ULOGIN_REGISTERERROR_FAILED_TO_REGISTER_CODE") % code


func show_error(msg: String, steam: bool = false):
    if steam:
        steam_error.visible = true
        steam_error_text.text = msg
    else:
        error.visible = true
        error_text.text = msg
    await Main.vibrate_error(steam_error if steam else error)

func _on_continue_pressed():
    var username: String = username_line.text.rstrip(" ")
    var email: String = email_line.text.rstrip(" ")
    var password: String = password_line.text

    email = email.to_lower()
    error.visible = false

    if !email:
        return await show_error(tr("ULOGIN_REGISTERERROR_PROVIDE_EMAIL"))
    if !username:
        return await show_error(tr("ULOGIN_REGISTERERROR_PROVIDE_USERNAME"))
    if username.length() < 4:
        return await show_error(tr("ULOGIN_REGISTERERROR_USERNAME_LENGTH_SHORT"))
    if username.length() > 20:
        return await show_error(tr("ULOGIN_REGISTERERROR_USERNAME_LENGTH_HUGE"))
    if password.length() < 8:
        return await show_error(tr("ULOGIN_REGISTERERROR_PASSWORD_LENGTH_SHORT"))
    if !regex.search(username):
        return await show_error(tr("ULOGIN_REGISTERERROR_USERNAME_LOWERCASE"))

    var token = Utils.get_token(email)
    if not token:
        var send_code: SendCode = load("res://scenes/popup/send_code.tscn").instantiate()
        send_code.setup(email, username)
        UiManager.add_node_to_ui(send_code)
        token = await send_code.on_verified
        Utils.set_token(token, email)
        _on_verification(token)
    else:
        _on_verification(token)


func _on_verification(token: String):
    var username: String = username_line.text.rstrip(" ")
    var email: String = email_line.text.rstrip(" ")
    var password: String = password_line.text
    email = email.to_lower()

    play.toggle_loading()
    var result = await Server.register(email, username, password, token)
    if result != OK:
        play.toggle_loading()
        await show_error(get_error_message(result))
        return

    owner.login(username, password)

func _on_steam_register():
    Main.show_popup(
        "This will create a *new* account linked to your Steam ID, proceed?", "Register", 
        "Yes", false, "No", func(): _on_platform_confirm("steam"), func(): return
    )

func _on_platform_confirm(platform: String):
    steam_error.visible = false
    var username = %platform_username.text

    if username.length() < 4:
        return await show_error(tr("ULOGIN_REGISTERERROR_USERNAME_LENGTH_SHORT"), true)
    elif username.length() > 20:
        return await show_error(tr("ULOGIN_REGISTERERROR_USERNAME_LENGTH_HUGE"), true)
    elif !regex.search(username):
        return await show_error(tr("ULOGIN_REGISTERERROR_USERNAME_LOWERCASE"), true)

    if platform == "steam":
        _on_steam_continue(username)
    elif platform == "apple":
        _on_apple_continue(username)
    elif platform == "google":
        _on_google_continue(username)


func _on_steam_continue(username: String):
    UiManager.block_all_inputs("steam")
    %steam_register.toggle_loading()

    var result = await Server.register_steam(username)
    if result != OK:
        %steam_register.toggle_loading()
        await show_error(get_error_message(result), true)
    else:
        owner._on_steam_pressed()

    UiManager.release_all_inputs_block()

func _on_apple_register():
    Main.show_popup(
        "This will create a *new* account linked to your Apple ID, proceed?", "Register", 
        "Yes", false, "No", func(): _on_platform_confirm("apple"), func(): return
    )

func _on_apple_continue(username: String):
    UiManager.block_all_inputs("apple")
    %apple_register.toggle_loading()
    Apple.on_token_received.connect(_on_apple_confirm.bind(username))
    Apple.godot_apple_auth.sign_in()

func _on_apple_confirm(token: String, username: String):
    if not token:
        error.visible = true
        error_text.text = "Failed to authenticate via Apple"
        await Main.vibrate_error(error)
    else:
        var result = await Server.register_apple(username, token)
        if result != OK:
            %apple_register.toggle_loading()
            await show_error(get_error_message(result), true)
        else:
            owner._on_apple_pressed()
    Apple.on_token_received.disconnect(_on_apple_confirm)
    UiManager.release_all_inputs_block()

func _on_google_register():
    Main.show_popup(
        "This will create a *new* account linked to your Google ID, proceed?", "Register", 
        "Yes", false, "No", func(): _on_platform_confirm("google"), func(): return
    )

func _on_google_continue(username: String):
    UiManager.block_all_inputs("google")
    %google_register.toggle_loading()
    play_games_sign_in_client.server_side_access_requested.connect(_on_google_confirm.bind(username))
    play_games_sign_in_client.request_server_side_access("842976245890-u5n3rguem24n61ap3oss2lhom67oh9t7.apps.googleusercontent.com", true)

func _on_google_confirm(token: String, username: String):
    if not token:
        error.visible = true
        error_text.text = "Failed to authenticate via Google"
        await Main.vibrate_error(error)
    else:
        var result = await Server.register_google(username, token)
        if result != OK:
            %google_register.toggle_loading()
            await show_error(get_error_message(result), true)
        else:
            owner._on_google_pressed()
    play_games_sign_in_client.server_side_access_requested.disconnect(_on_google_confirm)
    UiManager.release_all_inputs_block()

func _on_platform_username_text_changed(new_text: String) -> void :
    %platform_username.text = new_text
    %platform_username.caret_column = new_text.length()
