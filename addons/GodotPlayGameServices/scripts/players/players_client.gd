@icon("res://addons/GodotPlayGameServices/assets/icons/players_client.svg")
class_name PlayGamesPlayersClient extends Node









signal friends_loaded(friends: Array[PlayGamesPlayer])





signal player_searched(player: PlayGamesPlayer)





signal current_player_loaded(current_player: PlayGamesPlayer)

func _ready() -> void :
    _connect_signals()

func _connect_signals() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.friendsLoaded.connect( func(friends_json: String):
            var safe_array: = GodotPlayGameServices.json_marshaller.safe_parse_array(friends_json)
            var friends: Array[PlayGamesPlayer] = []
            for dictionary: Dictionary in safe_array:
                friends.append(PlayGamesPlayer.new(dictionary))

            friends_loaded.emit(friends)
        )
        GodotPlayGameServices.android_plugin.playerSearched.connect( func(friend_json: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(friend_json)
            player_searched.emit(PlayGamesPlayer.new(safe_dictionary))
        )
        GodotPlayGameServices.android_plugin.currentPlayerLoaded.connect( func(friend_json: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(friend_json)
            current_player_loaded.emit(PlayGamesPlayer.new(safe_dictionary))
        )














func load_friends(page_size: int, force_reload: bool, ask_for_permission: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadFriends(
            page_size, 
            force_reload, 
            ask_for_permission
        )





func compare_profile(other_player_id: String) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.compareProfile(other_player_id)













func compare_profile_with_alternative_name_hints(
    other_player_id: String, 
    other_player_in_game_name: String, 
    current_player_in_game_name: String
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.compareProfileWithAlternativeNameHints(
            other_player_id, 
            other_player_in_game_name, 
            current_player_in_game_name
        )




func search_player() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.searchPlayer()










func load_current_player(force_reload: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadCurrentPlayer(force_reload)
