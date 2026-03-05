class_name PlayGamesLeaderboardVariant extends RefCounted





enum TimeSpan{
    TIME_SPAN_DAILY = 0, 
    TIME_SPAN_WEEKLY = 1, 
    TIME_SPAN_ALL_TIME = 2
}


enum Collection{
    COLLECTION_PUBLIC = 0, 
    COLLECTION_FRIENDS = 3
}

var display_player_rank: String
var display_player_score: String
var num_scores: int
var player_rank: int
var player_score_tag: String
var raw_player_score: int
var has_player_info: bool
var collection: Collection
var time_span: TimeSpan



func _init(dictionary: Dictionary) -> void :
    if dictionary.has("displayPlayerRank"): display_player_rank = dictionary.displayPlayerRank
    if dictionary.has("displayPlayerScore"): display_player_score = dictionary.displayPlayerScore
    if dictionary.has("numScores"): num_scores = dictionary.numScores
    if dictionary.has("playerRank"): player_rank = dictionary.playerRank
    if dictionary.has("playerScoreTag"): player_score_tag = dictionary.playerScoreTag
    if dictionary.has("rawPlayerScore"): raw_player_score = dictionary.rawPlayerScore
    if dictionary.has("hasPlayerInfo"): has_player_info = dictionary.hasPlayerInfo
    if dictionary.has("collection"): collection = Collection.get(dictionary.collection)
    if dictionary.has("timeSpan"): time_span = TimeSpan.get(dictionary.timeSpan)

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("display_player_rank: %s" % display_player_rank)
    result.append("display_player_score: %s" % display_player_score)
    result.append("num_scores: %s" % num_scores)
    result.append("player_rank: %s" % player_rank)
    result.append("player_score_tag: %s" % player_score_tag)
    result.append("raw_player_score: %s" % raw_player_score)
    result.append("has_player_info: %s" % has_player_info)
    result.append("collection: %s" % str(collection))
    result.append("time_span: %s" % str(time_span))

    return ", ".join(result)
