class_name PlayGamesAchievement extends RefCounted





enum Type{
    TYPE_STANDARD = 0, 
    TYPE_INCREMENTAL = 1
}


enum State{
    STATE_UNLOCKED = 0, 
    STATE_REVEALED = 1, 
    STATE_HIDDEN = 2
}

var achievement_id: String
var achievement_name: String
var description: String
var player: PlayGamesPlayer
var type: Type
var state: State
var xp_value: int
var revealed_image_uri: String
var unlocked_image_uri: String


var current_steps: int


var total_steps: int



var formatted_current_steps: String



var formatted_total_steps: String


var last_updated_timestamp: int


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("achievementId"): achievement_id = dictionary.achievementId
    if dictionary.has("name"): achievement_name = dictionary.name
    if dictionary.has("description"): description = dictionary.description
    if dictionary.has("player"): player = PlayGamesPlayer.new(dictionary.player)
    if dictionary.has("type"): type = Type[dictionary.type]
    if dictionary.has("state"): state = State[dictionary.state]
    if dictionary.has("xpValue"): xp_value = dictionary.xpValue
    if dictionary.has("revealedImageUri"): revealed_image_uri = dictionary.revealedImageUri
    if dictionary.has("unlockedImageUri"): unlocked_image_uri = dictionary.unlockedImageUri
    if dictionary.has("currentSteps"): current_steps = dictionary.currentSteps
    if dictionary.has("totalSteps"): total_steps = dictionary.totalSteps
    if dictionary.has("formattedCurrentSteps"): formatted_current_steps = dictionary.formattedCurrentSteps
    if dictionary.has("formattedTotalSteps"): formatted_total_steps = dictionary.formattedTotalSteps
    if dictionary.has("lastUpdatedTimestamp"): last_updated_timestamp = dictionary.lastUpdatedTimestamp

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("achievement_id: %s" % achievement_id)
    result.append("achievement_name: %s" % achievement_name)
    result.append("description: %s" % description)
    result.append("player: {%s}" % str(player))
    result.append("type: %s" % Type.find_key(type))
    result.append("state: %s" % State.find_key(state))
    result.append("xp_value: %s" % xp_value)
    result.append("revealed_image_uri: %s" % revealed_image_uri)
    result.append("unlocked_image_uri: %s" % unlocked_image_uri)
    result.append("current_steps: %s" % current_steps)
    result.append("total_steps: %s" % total_steps)
    result.append("formatted_current_steps: %s" % formatted_current_steps)
    result.append("formatted_total_steps: %s" % formatted_total_steps)
    result.append("last_updated_timestamp: %s" % last_updated_timestamp)

    return ", ".join(result)
