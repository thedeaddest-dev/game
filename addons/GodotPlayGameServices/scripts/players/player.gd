class_name PlayGamesPlayer extends RefCounted





enum FriendsListVisibilityStatus{
    FEATURE_UNAVAILABLE = 3, 
    REQUEST_REQUIRED = 2, 
    UNKNOWN = 0, 
    VISIBLE = 1
}


enum PlayGamesPlayerFriendStatus{
    FRIEND = 4, 
    NO_RELATIONSHIP = 0, 
    UNKNOWN = -1
}

var banner_image_landscape_uri: String
var banner_image_portrait_uri: String
var friends_list_visibility_status: FriendsListVisibilityStatus
var display_name: String
var hi_res_image_uri: String
var icon_image_uri: String
var level_info: PlayGamesPlayerLevelInfo
var player_id: String
var friend_status: PlayGamesPlayerFriendStatus
var retrieved_timestamp: int
var title: String
var has_hi_res_image: bool
var has_icon_image: bool


func _init(dictionary: Dictionary) -> void :
    if dictionary.has("bannerImageLandscapeUri"): banner_image_landscape_uri = dictionary.bannerImageLandscapeUri
    if dictionary.has("bannerImagePortraitUri"): banner_image_portrait_uri = dictionary.bannerImagePortraitUri
    if dictionary.has("friendsListVisibilityStatus"): friends_list_visibility_status = FriendsListVisibilityStatus.get(dictionary.friendsListVisibilityStatus)
    if dictionary.has("displayName"): display_name = dictionary.displayName
    if dictionary.has("hiResImageUri"): hi_res_image_uri = dictionary.hiResImageUri
    if dictionary.has("iconImageUri"): icon_image_uri = dictionary.iconImageUri
    if dictionary.has("levelInfo"): level_info = PlayGamesPlayerLevelInfo.new(dictionary.levelInfo)
    if dictionary.has("playerId"): player_id = dictionary.playerId
    if dictionary.has("friendStatus"): friend_status = PlayGamesPlayerFriendStatus.get(dictionary.friendStatus)
    if dictionary.has("retrievedTimestamp"): retrieved_timestamp = dictionary.retrievedTimestamp
    if dictionary.has("title"): title = dictionary.title
    if dictionary.has("hasHiResImage"): has_hi_res_image = dictionary.hasHiResImage
    if dictionary.has("hasIconImage"): has_icon_image = dictionary.hasIconImage

func _to_string() -> String:
    var result: = PackedStringArray()

    result.append("banner_image_landscape_uri: %s" % banner_image_landscape_uri)
    result.append("banner_image_portrait_uri: %s" % banner_image_portrait_uri)
    result.append("friends_list_visibility_status: %s" % FriendsListVisibilityStatus.find_key(friends_list_visibility_status))
    result.append("display_name: %s" % display_name)
    result.append("hi_res_image_uri: %s" % hi_res_image_uri)
    result.append("icon_image_uri: %s" % icon_image_uri)
    result.append("level_info: {%s}" % str(level_info))
    result.append("player_id: %s" % player_id)
    result.append("friend_status: %s" % PlayGamesPlayerFriendStatus.find_key(friend_status))
    result.append("retrieved_timestamp: %s" % retrieved_timestamp)
    result.append("title: %s" % title)
    result.append("has_hi_res_image: %s" % has_hi_res_image)
    result.append("has_icon_image: %s" % has_icon_image)

    return ", ".join(result)
