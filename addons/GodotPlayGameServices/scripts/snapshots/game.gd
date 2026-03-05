class_name PlayGamesGame extends RefCounted




var are_snapshots_enabled: bool
var achievement_total_count: int
var application_id: String
var description: String
var developer_name: String
var display_name: String
var leaderboard_count: int
var primary_category: String
var secondary_category: String
var theme_color: String
var has_gamepad_support: bool
var hi_res_image_uri: String
var icon_image_uri: String
var featured_image_uri: String


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("areSnapshotsEnabled"): are_snapshots_enabled = dictionary.areSnapshotsEnabled
    if dictionary.has("achievementTotalCount"): achievement_total_count = dictionary.achievementTotalCount
    if dictionary.has("applicationId"): application_id = dictionary.applicationId
    if dictionary.has("description"): description = dictionary.description
    if dictionary.has("developerName"): developer_name = dictionary.developerName
    if dictionary.has("displayName"): display_name = dictionary.displayName
    if dictionary.has("leaderboardCount"): leaderboard_count = dictionary.leaderboardCount
    if dictionary.has("primaryCategory"): primary_category = dictionary.primaryCategory
    if dictionary.has("secondaryCategory"): secondary_category = dictionary.secondaryCategory
    if dictionary.has("themeColor"): theme_color = dictionary.themeColor
    if dictionary.has("hasGamepadSupport"): has_gamepad_support = dictionary.hasGamepadSupport
    if dictionary.has("hiResImageUri"): hi_res_image_uri = dictionary.hiResImageUri
    if dictionary.has("iconImageUri"): icon_image_uri = dictionary.iconImageUri
    if dictionary.has("featuredImageUri"): featured_image_uri = dictionary.featuredImageUri

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("are_snapshots_enabled: %s" % are_snapshots_enabled)
    result.append("achievement_total_count: %s" % achievement_total_count)
    result.append("application_id: %s" % application_id)
    result.append("description: %s" % description)
    result.append("developer_name: %s" % developer_name)
    result.append("display_name: %s" % display_name)
    result.append("leaderboard_count: %s" % leaderboard_count)
    result.append("primary_category: %s" % primary_category)
    result.append("secondary_category: %s" % secondary_category)
    result.append("theme_color: %s" % theme_color)
    result.append("has_gamepad_support: %s" % has_gamepad_support)
    result.append("hi_res_image_uri: %s" % hi_res_image_uri)
    result.append("icon_image_uri: %s" % icon_image_uri)
    result.append("featured_image_uri: %s" % featured_image_uri)

    return ", ".join(result)
