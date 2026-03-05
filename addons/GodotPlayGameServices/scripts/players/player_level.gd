class_name PlayGamesPlayerLevel extends RefCounted




var level_number: int
var max_xp: int
var min_xp: int


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("levelNumber"): level_number = dictionary.levelNumber
    if dictionary.has("maxXp"): max_xp = dictionary.maxXp
    if dictionary.has("minXp"): min_xp = dictionary.minXp

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("level_number: %s" % level_number)
    result.append("max_xp: %s" % max_xp)
    result.append("min_xp: %s" % min_xp)

    return ", ".join(result)
