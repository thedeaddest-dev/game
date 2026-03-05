class_name Friend

var level: int
var user_id: String
var avatar: String
var display_name: String
var online: bool
var metadata: Variant
var texture: Variant


func _init(data: Dictionary) -> void :
    level = data["level"]
    user_id = data["userId"]
    avatar = data["avatar"]
    display_name = data["display_name"]
    online = data["online"]

func get_fname():
    return display_name.split(" ")[0]

func get_short_name():
    return display_name.split(" ")[0] + "'s"

func load_metadata():
    if metadata:
        return true
    var res = await Server.rpc_call("get_friend", {"userId": user_id}, true)
    if not res or not res["success"]:
        return false
    metadata = res["data"]
    return true
