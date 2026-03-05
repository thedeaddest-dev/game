extends PopupMain
class_name Minimap


func _ready():
    var player_location: String = Server.Player.location.name
    var player_area: String = Server.Player.area.name

    var map_name: String
    match player_location:
        "moon":
            map_name = player_area
        _:
            map_name = player_location
    %popup.texture = load("res://assets/scenes/maps/%s.png" % map_name)
    super._ready()
    place_dot(map_name)


    if ResourceLoader.exists("res://scenes/popup/minimap/marker_placement/%s.tscn" % map_name):
        var marker_placement = load("res://scenes/popup/minimap/marker_placement/%s.tscn" % map_name).instantiate()
        %popup.add_child(marker_placement)


func place_dot(location_name: String):
    var current_player_coordinates = WorldManager.player.position
    match location_name:
        "sunfall_shores":
            var start_map_coordinates = Vector2(422.0, 76.0)
            var start_player_coordinates = Vector2(3399.0, 206.0)
            var player_coordinates_difference = (
                current_player_coordinates - start_player_coordinates
            )
            player_coordinates_difference /= 19
            %dot.position = start_map_coordinates + player_coordinates_difference
        "forest":
            var start_map_coordinates = Vector2(167.0, 257.0)
            var start_player_coordinates = Vector2(-135.0, 213.0)
            var player_coordinates_difference = (
                current_player_coordinates - start_player_coordinates
            )
            player_coordinates_difference /= 16.5
            %dot.position = start_map_coordinates + player_coordinates_difference
        "village":
            var start_map_coordinates = Vector2(425.0, 97.0)
            var start_player_coordinates = Vector2(1007.5, -491.0)
            var player_coordinates_difference = (
                current_player_coordinates - start_player_coordinates
            )
            player_coordinates_difference /= 14
            %dot.position = start_map_coordinates + player_coordinates_difference
        "mount_gemma":
            var start_map_coordinates = Vector2(410.0, 363.0)
            var start_player_coordinates = Vector2(-737.0, 479.0)
            var player_coordinates_difference = (
                current_player_coordinates - start_player_coordinates
            )
            player_coordinates_difference /= 17.5
            %dot.position = start_map_coordinates + player_coordinates_difference
        _:
            %dot.visible = false
    pass


func _on_close_pressed() -> void :
    super._on_exit_pressed()
