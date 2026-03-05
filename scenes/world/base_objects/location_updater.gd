extends Area2D
@export var location: String = ""
@export var area: int = 0


func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        var current_area_id = Server.Player.area.id
        var current_location = Server.Player.location.name

        if current_area_id != area and location == current_location:
            await WorldManager.lock_player_while_update_location_rpc_active()
            await Server.update_location(location, area)
            if location in ["sunfall_shores", "forest", "miscrian_jungle"]:
                SoundManager.play_current_main()
