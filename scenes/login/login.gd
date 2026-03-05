extends Control

@onready var sign_in_panel: SignInPanel = %sign_in_panel
@onready var register_panel: RegisterPanel = %register_panel

var tab_active = load("res://assets/scenes/battle/v2/TabButtonActive.png")
var tab_inactive = load("res://assets/scenes/battle/v2/TabButtonInactive.png")

func _ready():
    UiTweenAnimator.node_fadein_dark(self)
    SoundManager.play_main("login")
    %version.text = tr("GVERSION") % Server.version
    UiManager.release_all_inputs_block()

    if SteamEngine.initialized:
        %steam.visible = true
        %steam_register.visible = true
        %platform_register.visible = true

    if Apple.initialized:
        %apple.visible = true
        %platform_register.visible = true
        %apple_register.visible = true

    if Google.connected:
        %google.visible = true
        %platform_register.visible = true
        %google_register.visible = true

func login(email, password) -> void :
    sign_in_panel._on_continue_pressed(email, password)


func switch() -> void :
    sign_in_panel.visible = not sign_in_panel.visible
    register_panel.visible = not sign_in_panel.visible

    %login.texture_normal = tab_active if sign_in_panel.visible else tab_inactive
    %register.texture_normal = tab_inactive if sign_in_panel.visible else tab_active
    %login.disabled = sign_in_panel.visible
    %register.disabled = !sign_in_panel.visible


func _on_steam_pressed() -> void :
    sign_in_panel._on_steam_pressed()

func _on_apple_pressed() -> void :
    sign_in_panel._on_apple_pressed()

func _on_google_pressed() -> void :
    sign_in_panel._on_google_pressed()

func _on_apple_register_pressed() -> void :
    register_panel._on_apple_register()

func _on_google_register_pressed() -> void :
    register_panel._on_google_register()

func _on_successful_login() -> void :
    sign_in_panel._on_successful_login()


func _on_down_pressed() -> void :
    %accounts_scroll.scroll_vertical += 60
    update_arrows()


func _on_up_pressed() -> void :
    %accounts_scroll.scroll_vertical -= 60
    update_arrows()

func update_arrows():
    var scrollbar: VScrollBar = %accounts_scroll.get_v_scroll_bar()
    %up.modulate.a = 1.0
    %down.modulate.a = 1.0
    if scrollbar.value == 0:
        %up.modulate.a = 0.2

    if scrollbar.value == scrollbar.max_value - 300:
        %down.modulate.a = 0.2
