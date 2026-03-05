extends Node

var initialized: bool = false
var api: Object = null

func _ready():
    if OS.has_feature("mobile"):
        return

    if !Engine.has_singleton("Steam"):
        return

    api = Engine.get_singleton("Steam")
    OS.set_environment("SteamAppId", str(3628960))
    OS.set_environment("SteamGameId", str(3628960))

    var initialize_response: Dictionary = api.steamInitEx()
    if initialize_response["status"] > api.STEAM_API_INIT_RESULT_OK:
        printerr("Failed to initialize Steam: %s" % initialize_response)
    else:
        initialized = true

func _process(_delta: float) -> void :
    if initialized:
        api.run_callbacks()
