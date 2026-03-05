class_name PlayGamesLeaderboardScore extends RefCounted




var display_rank: String
var display_score: String
var rank: int
var raw_score: int
var score_holder: PlayGamesPlayer
var score_holder_display_name: String
var score_holder_hi_res_image_uri: String
var score_holder_icon_image_uri: String
var score_tag: String
var timestamp_millis: int


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("displayRank"): display_rank = dictionary.displayRank
    if dictionary.has("displayScore"): display_score = dictionary.displayScore
    if dictionary.has("rank"): rank = dictionary.rank
    if dictionary.has("rawScore"): raw_score = dictionary.rawScore
    if dictionary.has("scoreHolder"): score_holder = PlayGamesPlayer.new(dictionary.scoreHolder)
    if dictionary.has("scoreHolderDisplayName"): score_holder_display_name = dictionary.scoreHolderDisplayName
    if dictionary.has("scoreHolderHiResImageUri"): score_holder_hi_res_image_uri = dictionary.scoreHolderHiResImageUri
    if dictionary.has("scoreHolderIconImageUri"): score_holder_icon_image_uri = dictionary.scoreHolderIconImageUri
    if dictionary.has("scoreTag"): score_tag = dictionary.scoreTag
    if dictionary.has("timestampMillis"): timestamp_millis = dictionary.timestampMillis

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("display_rank: %s" % display_rank)
    result.append("display_score: %s" % display_score)
    result.append("rank: %s" % rank)
    result.append("raw_score: %s" % raw_score)
    result.append("score_holder: {%s}" % str(score_holder))
    result.append("score_holder_display_name: %s" % score_holder_display_name)
    result.append("score_holder_hi_res_image_uri: %s" % score_holder_hi_res_image_uri)
    result.append("score_holder_icon_image_uri: %s" % score_holder_icon_image_uri)
    result.append("score_tag: %s" % score_tag)
    result.append("timestamp_millis: %s" % timestamp_millis)

    return ", ".join(result)
