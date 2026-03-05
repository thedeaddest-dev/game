class_name PlayGamesSnapshotConflict extends RefCounted




var origin: String
var conflict_id: String
var conflicting_snapshot: PlayGamesSnapshot
var server_snapshot: PlayGamesSnapshot


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("origin"): origin = dictionary.origin
    if dictionary.has("conflictId"): conflict_id = dictionary.conflictId
    if dictionary.has("conflictingSnapshot"): conflicting_snapshot = PlayGamesSnapshot.new(dictionary.conflictingSnapshot)
    if dictionary.has("serverSnapshot"): server_snapshot = PlayGamesSnapshot.new(dictionary.serverSnapshot)

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("origin: %s" % origin)
    result.append("conflict_id: %s" % conflict_id)
    result.append("conflicting_snapshot: {%s}" % conflicting_snapshot)
    result.append("server_snapshot: {%s}" % server_snapshot)

    return ", ".join(result)
