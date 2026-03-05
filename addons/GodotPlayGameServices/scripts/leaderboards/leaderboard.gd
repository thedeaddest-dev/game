class_name PlayGamesLeaderboard extends RefCounted





enum ScoreOrder{
    SCORE_ORDER_LARGER_IS_BETTER = 1, 
    SCORE_ORDER_SMALLER_IS_BETTER = 0
}

var leaderboard_id: String
var display_name: String
var icon_image_uri: String
var score_order: ScoreOrder


var variants: Array[PlayGamesLeaderboardVariant] = []



func _init(dictionary: Dictionary) -> void :
    if dictionary.has("leaderboardId"): leaderboard_id = dictionary.leaderboardId
    if dictionary.has("displayName"): display_name = dictionary.displayName
    if dictionary.has("iconImageUri"): icon_image_uri = dictionary.iconImageUri
    if dictionary.has("scoreOrder"): score_order = ScoreOrder.get(dictionary.scoreOrder)
    if dictionary.has("variants"):
        for variant: Dictionary in dictionary.variants:
            variants.append(PlayGamesLeaderboardVariant.new(variant))

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("leaderboard_id: %s" % leaderboard_id)
    result.append("display_name: %s" % display_name)
    result.append("icon_image_uri: %s" % icon_image_uri)
    result.append("score_order: %s" % ScoreOrder.find_key(score_order))

    for variant: PlayGamesLeaderboardVariant in variants:
        result.append("{%s}" % str(variant))

    return ", ".join(result)
