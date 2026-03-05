extends Node

const PLUGIN_NAME: String = "AndroidIAPP"
var connected: bool = false
var billing_client = null

func _ready() -> void :
    if Engine.has_singleton(PLUGIN_NAME):
        billing_client = Engine.get_singleton(PLUGIN_NAME)
        billing_client.connected.connect(_on_connected)
        GodotPlayGameServices.initialize()
        if not billing_client.isReady:
            billing_client.startConnection()

func _on_connected() -> void :
    connected = true
    print("%s: Billing successfully connected" % PLUGIN_NAME)
