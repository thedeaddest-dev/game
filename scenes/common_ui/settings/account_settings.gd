extends Control
class_name AccountSettings

var play_games_sign_in_client

func _ready():
    %username.text = Server.Player.username
    %delete.visible = OS.has_feature("ios")

    if SteamEngine.initialized:
        if Server.Player.steam:
            %steam_id.text = SteamEngine.api.getFriendPersonaName(int(Server.Player.steam))
        else:
            %steam_id.visible = false
            %steam_link.visible = true
    else:
        if Server.Player.steam:
            %steam_id.text = Server.Player.steam
        else:
            %steam_id.text = "Not Linked"

    if Apple.initialized:
        if Server.Player.apple:
            %apple_id.text = Server.Player.apple
        else:
            %apple_id.visible = false
            %apple_link.visible = true
    else:
        if Server.Player.apple:
            %apple_id.text = Server.Player.apple
        else:
            %apple_id.text = "Not Linked"

    if Google.connected:
        play_games_sign_in_client = PlayGamesSignInClient.new()
        add_child(play_games_sign_in_client)
        if Server.Player.google:
            %google_id.text = Server.Player.google
        else:
            %google_id.visible = false
            %google_link.visible = true
    else:
        if Server.Player.google:
            %google_id.text = Server.Player.google
        else:
            %google_id.text = "Not Linked"

    if Server.Player.email:
        %email_id.text = Server.Player.email
    else:
        %email_id.visible = false
        %email_link.visible = true


func _on_steam_link_pressed() -> void :
    %steam_link.toggle_loading()
    var ticket_string = await Server.get_steam_ticket()
    if not ticket_string:
        Main.show_popup("There was an error authenticating your Steam profile")
        %steam_link.toggle_loading()
        return

    var res = await Server.client.link_steam_async(Server._session, ticket_string, false)
    if res.is_exception():
        %steam_link.toggle_loading()
        if res.get_exception().status_code == 409:
            Main.show_popup("This Steam ID is already in use")
        else:
            Main.show_popup("There was an error linking your Steam profile")
        return
    else:
        Server.Player.steam = SteamEngine.api.getSteamID()
        %steam_link.visible = false
        %steam_id.visible = true
        %steam_id.text = SteamEngine.api.getFriendPersonaName(int(Server.Player.steam))


func _on_apple_link_pressed() -> void :
    %apple_link.toggle_loading()
    Apple.on_token_received.connect(_on_apple_confirm)
    Apple.godot_apple_auth.sign_in()

func _on_apple_confirm(token: Variant):
    Apple.on_token_received.disconnect(_on_apple_confirm)
    if not token:
        Main.show_popup("Failed to authenticate via Apple")
        %apple_link.toggle_loading()
    else:
        var res = await Server.client.link_apple_async(Server._session, token)
        if res.is_exception():
            %apple_link.toggle_loading()
            if res.get_exception().status_code == 409:
                Main.show_popup("This Apple ID is already in use")
            else:
                Main.show_popup("There was an error linking your Apple ID")
            return
        else:
            Server.Player.apple = "Linked"
            %apple_link.visible = false
            %apple_id.visible = true
            %apple_id.text = "Linked"

func _on_google_link_pressed() -> void :
    %google_link.toggle_loading()
    play_games_sign_in_client.server_side_access_requested.connect(_on_google_confirm)
    play_games_sign_in_client.request_server_side_access("842976245890-u5n3rguem24n61ap3oss2lhom67oh9t7.apps.googleusercontent.com", true)

func _on_google_confirm(token: Variant):
    play_games_sign_in_client.server_side_access_requested.disconnect(_on_google_confirm)
    if not token:
        Main.show_popup("Failed to authenticate via Google")
        %google_link.toggle_loading()
    else:
        var res = await Server.client.link_google_async(Server._session, token)
        if res.is_exception():
            %google_link.toggle_loading()
            if res.get_exception().status_code == 409:
                Main.show_popup("This Google ID is already in use")
            else:
                Main.show_popup("There was an error linking your Google ID")
            return
        else:
            Server.Player.google = "Linked"
            %google_link.visible = false
            %google_id.visible = true
            %google_id.text = "Linked"

func _on_email_link_pressed() -> void :
    var link_email: ForgotPassword = load("res://scenes/popup/forgot_password.tscn").instantiate()
    link_email.link = true
    link_email.on_email_entered.connect( func(email: String): _on_link_confirm(email))
    UiManager.add_node_to_ui(link_email)

func _on_link_confirm(email: String):
    var send_link_code: SendLinkCode = load("res://scenes/popup/send_link_code.tscn").instantiate()
    send_link_code.setup(email)
    send_link_code.on_link.connect( func(_email: String):
        Server.Player.email = _email
        %email_link.visible = false
        %email_id.visible = true
        %email_id.text = _email
    )
    UiManager.add_node_to_ui(send_link_code)


func _on_delete_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/popup/delete_account.tscn").instantiate())
