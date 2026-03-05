class_name PlayGamesLeaderboardScores extends RefCounted




var leaderboard: PlayGamesLeaderboard
var scores: Array[PlayGamesLeaderboardScore]



func _init(dictionary: Dictionary) -> void :
    if dictionary.has("leaderboard"): leaderboard = PlayGamesLeaderboard.new(dictionary.leaderboard)
    if dictionary.has("scores"):
        for score: Dictionary in dictionary.scores:
            scores.append(PlayGamesLeaderboardScore.new(score))

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("leaderboard: %s" % leaderboard)

    for score: PlayGamesLeaderboardScore in scores:
        result.append("{%s}" % str(score))

    return ", ".join(result)
