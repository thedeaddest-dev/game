class_name PlayGamesSnapshotMetadata extends RefCounted




var snapshot_id: String
var unique_name: String
var description: String
var cover_image_aspect_ratio: int
var progress_value: int
var last_modified_timestamp: int
var played_time: int
var has_change_pending: bool
var owner: PlayGamesPlayer
var game: PlayGamesGame
var device_name: String
var cover_image_uri: String


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("snapshotId"): snapshot_id = dictionary.snapshotId
    if dictionary.has("uniqueName"): unique_name = dictionary.uniqueName
    if dictionary.has("description"): description = dictionary.description
    if dictionary.has("coverImageAspectRatio"): cover_image_aspect_ratio = dictionary.coverImageAspectRatio
    if dictionary.has("progressValue"): progress_value = dictionary.progressValue
    if dictionary.has("lastModifiedTimestamp"): last_modified_timestamp = dictionary.lastModifiedTimestamp
    if dictionary.has("playedTime"): played_time = dictionary.playedTime
    if dictionary.has("hasChangePending"): has_change_pending = dictionary.hasChangePending
    if dictionary.has("owner"): owner = PlayGamesPlayer.new(dictionary.owner)
    if dictionary.has("game"): game = PlayGamesGame.new(dictionary.game)
    if dictionary.has("deviceName"): device_name = dictionary.deviceName
    if dictionary.has("coverImageUri"): cover_image_uri = dictionary.coverImageUri

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("snapshot_id: %s" % snapshot_id)
    result.append("unique_name: %s" % unique_name)
    result.append("description: %s" % description)
    result.append("cover_image_aspect_ratio: %s" % cover_image_aspect_ratio)
    result.append("progress_value: %s" % progress_value)
    result.append("last_modified_timestamp: %s" % last_modified_timestamp)
    result.append("played_time: %s" % played_time)
    result.append("has_change_pending: %s" % has_change_pending)
    result.append("owner: {%s}" % str(owner))
    result.append("game: {%s}" % str(game))
    result.append("device_name: %s" % device_name)
    result.append("cover_image_uri: %s" % cover_image_uri)

    return ", ".join(result)
