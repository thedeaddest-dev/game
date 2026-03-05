@icon("res://addons/GodotPlayGameServices/assets/icons/leaderboards_client.svg")
class_name PlayGamesLeaderboardsClient extends Node









signal score_submitted(is_submitted: bool, leaderboard_id: String)






signal score_loaded(leaderboard_id: String, score: PlayGamesLeaderboardScore)





signal player_centered_scores_loaded(leaderboard_id: String, leaderboard_scores: PlayGamesLeaderboardScores)





signal top_scores_loaded(leaderboard_id: String, leaderboard_scores: PlayGamesLeaderboardScores)





signal all_leaderboards_loaded(leaderboards: Array[PlayGamesLeaderboard])





signal leaderboard_loaded(leaderboard: PlayGamesLeaderboard)

func _ready() -> void :
    _connect_signals()

func _connect_signals() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.scoreSubmitted.connect( func(is_submitted: bool, leaderboard_id: String):
            score_submitted.emit(is_submitted, leaderboard_id)
        )
        GodotPlayGameServices.android_plugin.scoreLoaded.connect( func(leaderboard_id: String, json_data: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(json_data)
            score_loaded.emit(leaderboard_id, PlayGamesLeaderboardScore.new(safe_dictionary))
        )
        GodotPlayGameServices.android_plugin.allLeaderboardsLoaded.connect( func(leaderboards_json: String):
            var safe_array: = GodotPlayGameServices.json_marshaller.safe_parse_array(leaderboards_json)
            var leaderboards: Array[PlayGamesLeaderboard] = []
            for dictionary: Dictionary in safe_array:
                leaderboards.append(PlayGamesLeaderboard.new(dictionary))
            all_leaderboards_loaded.emit(leaderboards)
        )
        GodotPlayGameServices.android_plugin.leaderboardLoaded.connect( func(json_data: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(json_data)
            leaderboard_loaded.emit(PlayGamesLeaderboard.new(safe_dictionary))
        )
        GodotPlayGameServices.android_plugin.playerCenteredScoresLoaded.connect( func(leaderboard_id: String, json_data: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(json_data)
            player_centered_scores_loaded.emit(leaderboard_id, PlayGamesLeaderboardScores.new(safe_dictionary))
        )
        GodotPlayGameServices.android_plugin.topScoresLoaded.connect( func(leaderboard_id: String, json_data: String):
            var safe_dictionary: = GodotPlayGameServices.json_marshaller.safe_parse_dictionary(json_data)
            top_scores_loaded.emit(leaderboard_id, PlayGamesLeaderboardScores.new(safe_dictionary))
        )


func show_all_leaderboards() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.showAllLeaderboards()




func show_leaderboard(leaderboard_id: String) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.showLeaderboard(leaderboard_id)





func show_leaderboard_for_time_span(leaderboard_id: String, time_span: PlayGamesLeaderboardVariant.TimeSpan) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.showLeaderboardForTimeSpan(leaderboard_id, time_span)







func show_leaderboard_for_time_span_and_collection(
    leaderboard_id: String, 
    time_span: PlayGamesLeaderboardVariant.TimeSpan, 
    collection: PlayGamesLeaderboardVariant.Collection
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.showLeaderboardForTimeSpanAndCollection(leaderboard_id, time_span, collection)









func submit_score(leaderboard_id: String, score: int) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.submitScore(leaderboard_id, score)









func load_player_score(
    leaderboard_id: String, 
    time_span: PlayGamesLeaderboardVariant.TimeSpan, 
    collection: PlayGamesLeaderboardVariant.Collection
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadPlayerScore(leaderboard_id, time_span, collection)










func load_all_leaderboards(force_reload: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadAllLeaderboards(force_reload)










func load_leaderboard(leaderboard_id: String, force_reload: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadLeaderboard(leaderboard_id, force_reload)















func load_player_centered_scores(
    leaderboard_id: String, 
    time_span: PlayGamesLeaderboardVariant.TimeSpan, 
    collection: PlayGamesLeaderboardVariant.Collection, 
    max_results: int, 
    force_reload: bool
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadPlayerCenteredScores(
            leaderboard_id, 
            time_span, 
            collection, 
            max_results, 
            force_reload
        )














func load_top_scores(
    leaderboard_id: String, 
    time_span: PlayGamesLeaderboardVariant.TimeSpan, 
    collection: PlayGamesLeaderboardVariant.Collection, 
    max_results: int, 
    force_reload: bool
) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadTopScores(
            leaderboard_id, 
            time_span, 
            collection, 
            max_results, 
            force_reload
        )
