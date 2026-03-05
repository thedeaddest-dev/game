class_name PlayGamesPlayerLevelInfo extends RefCounted




var current_level: PlayGamesPlayerLevel
var current_xp_total: int
var last_level_up_timestamp: int
var next_level: PlayGamesPlayerLevel
var is_max_level: bool


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("currentLevel"): current_level = PlayGamesPlayerLevel.new(dictionary.currentLevel)
    if dictionary.has("currentXpTotal"): current_xp_total = dictionary.currentXpTotal
    if dictionary.has("lastLevelUpTimestamp"): last_level_up_timestamp = dictionary.lastLevelUpTimestamp
    if dictionary.has("nextLevel"): next_level = PlayGamesPlayerLevel.new(dictionary.nextLevel)
    if dictionary.has("isMaxLevel"): is_max_level = dictionary.isMaxLevel

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("current_level: {%s}" % str(current_level))
    result.append("current_xp_total: %s" % current_xp_total)
    result.append("last_level_up_timestamp: %s" % last_level_up_timestamp)
    result.append("next_level: {%s}" % str(next_level))
    result.append("is_max_level: %s" % is_max_level)

    return ", ".join(result)
