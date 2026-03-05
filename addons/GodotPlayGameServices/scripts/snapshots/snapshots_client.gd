@icon("res://addons/GodotPlayGameServices/assets/icons/snapshots_client.svg")
class_name PlayGamesSnapshotsClient extends Node









signal game_saved(is_saved: bool, save_data_name: String, save_data_description: String)






signal game_loaded(snapshot: PlayGamesSnapshot)




signal conflict_emitted(conflict: PlayGamesSnapshotConflict)




signal snapshots_loaded(snapshots: Array[PlayGamesSnapshotMetadata])

func _ready() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.gameSaved.connect(
            func(is_saved: bool, save_data_name: String, save_data_description: String):
                game_saved.emit(is_saved, save_data_name, save_data_description)
        )
        GodotPlayGameServices.android_plugin.gameLoaded.connect( func(json_data: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(json_data)
            if safe_dictionary.is_empty():
                game_loaded.emit(null)
            else:
                game_loaded.emit(PlayGamesSnapshot.new(safe_dictionary))
        )
        GodotPlayGameServices.android_plugin.conflictEmitted.connect( func(json_data: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(json_data)
            conflict_emitted.emit(PlayGamesSnapshotConflict.new(safe_dictionary))
        )
        GodotPlayGameServices.android_plugin.snapshotsLoaded.connect( func(json_data: String):
            var safe_array: = GodotPlayGameServices.json_marshaller.safe_parse_array(json_data)
            var snapshots: Array[PlayGamesSnapshotMetadata] = []
            for dictionary: Dictionary in safe_array:
                snapshots.append(PlayGamesSnapshotMetadata.new(dictionary))
            snapshots_loaded.emit(snapshots)
        )








func show_saved_games(
    title: String, 
    allow_add_button: bool, 
    allow_delete: bool, 
    max_snapshots: int
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.showSavedGames(title, allow_add_button, allow_delete, max_snapshots)









func save_game(
    file_name: String, 
    description: String, 
    save_data: PackedByteArray, 
    played_time_millis: int = 0, 
    progress_value: int = 0, 
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.saveGame(file_name, description, save_data, played_time_millis, progress_value)







func load_game(file_name: String, create_if_not_found: = false) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadGame(file_name, create_if_not_found)









func load_snapshots(force_reload: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadSnapshots(force_reload)




func delete_snapshot(snapshot_id: String) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.deleteSnapshot(snapshot_id)
