class_name PlayGamesEvent extends RefCounted




var description: String
var event_id: String
var formatted_value: String
var icon_image_uri: String
var name: String
var player: PlayGamesPlayer
var value: int
var is_visible: bool


func _init(dictionary: Dictionary) -> void :
    print(dictionary)
    if dictionary.has("description"): description = dictionary.description
    if dictionary.has("eventId"): event_id = dictionary.eventId
    if dictionary.has("formattedValue"): formatted_value = dictionary.formattedValue
    if dictionary.has("iconImageUri"): icon_image_uri = dictionary.iconImageUri
    if dictionary.has("name"): name = dictionary.name
    if dictionary.has("player"): player = PlayGamesPlayer.new(dictionary.player)
    if dictionary.has("value"): value = dictionary.value
    if dictionary.has("isVisible"): is_visible = dictionary.isVisible

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("description: %s" % description)
    result.append("event_id: %s" % event_id)
    result.append("formatted_value: %s" % formatted_value)
    result.append("icon_image_uri: %s" % icon_image_uri)
    result.append("name: %s" % name)
    result.append("player: {%s}" % str(player))
    result.append("value: %s" % value)
    result.append("is_visible: %s" % is_visible)

    return ", ".join(result)
