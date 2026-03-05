class_name PlayGamesSnapshot extends RefCounted





const DISPLAY_LIMIT_NONE: = -1

var content: PackedByteArray
var metadata: PlayGamesSnapshotMetadata


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("content"): content = dictionary.content
    if dictionary.has("metadata"): metadata = PlayGamesSnapshotMetadata.new(dictionary.metadata)

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("content: %s" % content)
    result.append("metadata: {%s}" % metadata)

    return ", ".join(result)
