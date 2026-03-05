extends Node

var godot_apple_auth
var initialized
var appstore

signal on_token_received(token: Variant)

func _ready():
    if Engine.has_singleton("GodotAppleAuth"):
        godot_apple_auth = Engine.get_singleton("GodotAppleAuth")
        godot_apple_auth.authorization.connect(_on_authorization)
        initialized = godot_apple_auth.is_available()

    if Engine.has_singleton("InAppStore"):
        appstore = Engine.get_singleton("InAppStore")
        appstore.set_auto_finish_transaction(true)

func _on_authorization(result: Dictionary):
    if result.has("error"):
        on_token_received.emit(null)
    else:
        on_token_received.emit(result.token)
