extends HBoxContainer
class_name SignInPanel

@onready var email_line: LineEdit = %email_input
@onready var password_line: LineEdit = %password_input
@onready var error: NinePatchRect = $info / line2 / error
@onready var error_text: Label = $info / line2 / error / error_text
@onready var filler: Control = %filler
@onready var play = %play

var play_games_sign_in_client

var tokens: Dictionary = {}

func _ready() -> void :
    if Google.connected:
        play_games_sign_in_client = PlayGamesSignInClient.new()
        add_child(play_games_sign_in_client)
    set_accounts()

func set_accounts():
    Settings.remove_duplicate_accounts()
    var accounts = Settings.get_setting("accounts", [])

    for account in %accounts_list.get_children():
        %accounts_list.remove_child(account)

    %no_accounts.visible = accounts.size() == 0
    %arrows.visible = accounts.size() > 3
    %down.visible = accounts.size() > 3

    for account in accounts:
        var player_account: Account = load("res://scenes/login/account.tscn").instantiate()
        player_account.setup(account)
        player_account.on_account_select.connect(_on_account_select)
        player_account.on_account_delete.connect(_on_account_delete)
        %accounts_list.add_child(player_account)

    %accounts_list.add_child(filler)

func get_error_message(code: int) -> String:
    match code:
        2, 13:
            return tr("ULOGIN_LOGINERROR_SERVER_UNAVAILABLE")
        163:
            return "Error authenticating to Steam"
        400, 401:
            return tr("ULOGIN_LOGINERROR_INVALID_CREDENTIALS")
        404:
            return tr("ULOGIN_LOGINERROR_ACCOUNT_NOT_FOUND")
        _:
            return tr("ULOGIN_LOGINERROR_FAILED_TO_LOGIN_CODE") % code

func _on_account_select(account: Dictionary):
    if account.has("password"):
        UiManager.block_all_inputs("login")
        _on_continue_pressed(account.username if account.username else account.email, account.password)
    else:
        if !OS.has_feature("mobile"):
            if SteamEngine.initialized:
                UiManager.block_all_inputs("login")
                _on_steam_pressed()
            else:
                Main.show_popup("Please launch Steam to login using this account")
        elif OS.has_feature("ios"):
            UiManager.block_all_inputs("login")
            _on_apple_pressed()
        elif OS.has_feature("android"):
            UiManager.block_all_inputs("login")
            _on_google_pressed()

func _on_account_delete(account: Dictionary):
    Settings.remove_account(account.user_id)
    set_accounts()

func _on_continue_pressed(email = "", password = ""):
    var _email = email_line.text if email == "" else email
    var _password = password_line.text if password == "" else password

    _email = _email.rstrip(" ")
    _email = _email.to_lower()
    error.visible = false
    error_text.text = ""

    if _password.length() < 8:
        return Main.show_popup(tr("ULOGIN_SHORT_PASSWORD_ERROR"))

    play.toggle_loading()

    var result = await Server.login(_email, _password)
    if result != OK:
        UiManager.release_all_inputs_block()
        error_text.text = get_error_message(result)
        play.toggle_loading()
        error.visible = true
        await Main.vibrate_error(error)
        return

    Settings.add_email_account({"email": _email, "password": _password})
    _on_successful_login(_email, _password)

func _on_successful_login(_email: String = "", _password: String = ""):
    UiManager.release_all_inputs_block()
    Loader.start_loading(5)

    if not await Server.get_player():
        printerr("Failed to fetch Player data")
        play.toggle_loading()
        return

    Loader.api_step_completed()
    WorldManager.update_user_location(Server.Player.location.name, Server.Player.area.id, "none", "login")
    if not await Server.get_miscrits():
        printerr("Failed to fetch Miscrits data")
        return

    Ui.login_ready()
    Loader.api_step_completed()

    await Server.get_player_seen()
    Loader.api_step_completed()

    await Server.socket.rpc_async("join_global")
    Loader.api_step_completed()
    play.toggle_loading()


func _on_register_switch_pressed() -> void :
    owner.switch()


func _on_forgot_password_pressed() -> void :
    error.visible = false
    error_text.text = ""
    var forgot_password: ForgotPassword = load("res://scenes/popup/forgot_password.tscn").instantiate()
    forgot_password.on_email_entered.connect( func(email: String):
        email_line.text = email
        _on_forgot_confirm()
    )
    UiManager.add_node_to_ui(forgot_password)


func _on_forgot_confirm():
    var email: String = email_line.text
    var send_reset_code: SendResetCode = load("res://scenes/popup/send_reset_code.tscn").instantiate()
    send_reset_code.setup(email)
    send_reset_code.on_reset.connect( func(password: String): password_line.text = password)
    UiManager.add_node_to_ui(send_reset_code)

func _on_steam_pressed():
    error.visible = false
    UiManager.block_all_inputs("steam")
    %steam.toggle_loading()
    var result = await Server.login_steam()
    if result != OK:
        error.visible = true
        error_text.text = "Steam ID not linked to any account" if result == 404 else get_error_message(result)
        await Main.vibrate_error(error)
    else:
        _on_successful_login()
    %steam.toggle_loading()
    UiManager.release_all_inputs_block()

func _on_apple_pressed():
    error.visible = false
    UiManager.block_all_inputs("apple")
    %apple.toggle_loading()
    Apple.on_token_received.connect(_on_apple_confirm)
    Apple.godot_apple_auth.sign_in()

func _on_apple_confirm(token: Variant):
    if not token:
        error.visible = true
        error_text.text = "Failed to authenticate via Apple"
        await Main.vibrate_error(error)
    else:
        var result = await Server.login_apple(token)
        if result != OK:
            error.visible = true
            error_text.text = "Apple ID not linked to any account" if result == 404 else get_error_message(result)
            await Main.vibrate_error(error)
        else:
            _on_successful_login()
    Apple.on_token_received.disconnect(_on_apple_confirm)
    %apple.toggle_loading()
    UiManager.release_all_inputs_block()

func _on_google_pressed():
    error.visible = false
    UiManager.block_all_inputs("google")
    %google.toggle_loading()
    play_games_sign_in_client.server_side_access_requested.connect(_on_google_confirm)
    play_games_sign_in_client.request_server_side_access("842976245890-u5n3rguem24n61ap3oss2lhom67oh9t7.apps.googleusercontent.com", true)

func _on_google_confirm(token: Variant):
    if not token:
        error.visible = true
        error_text.text = "Failed to authenticate via Google"
        await Main.vibrate_error(error)
    else:
        var result = await Server.login_google(token)
        if result != OK:
            error.visible = true
            error_text.text = "Google ID not linked to any account" if result == 404 else get_error_message(result)
            await Main.vibrate_error(error)
        else:
            _on_successful_login()
    play_games_sign_in_client.server_side_access_requested.disconnect(_on_google_confirm)
    %google.toggle_loading()
    UiManager.release_all_inputs_block()
