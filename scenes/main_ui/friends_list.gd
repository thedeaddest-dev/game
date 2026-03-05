extends HBoxContainer
class_name FriendList

@onready var left: TextureButton = %left
@onready var right: TextureButton = %right

var setup: bool = false
var max_pages: int = 0
var resort_timer: Timer
var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()


var friends: Dictionary[String, Friend]:
    get:
        return Server.friends


func _ready():
    Server.on_friend_remove.connect(_on_friend_remove)
    setup_resort_timer()


func login_ready():
    %left.disabled = true
    %right.disabled = true
    Server.socket.received_stream_presence.connect(_on_stream_presence)
    Server.socket.closed.connect(_on_close)
    if not setup:
        Server.reconnected.connect(_on_reconnect)
        setup_signals()
        setup = true
    await get_friends()
    set_friends()


func setup_resort_timer():
    resort_timer = Timer.new()
    resort_timer.one_shot = true
    resort_timer.wait_time = 0.5
    resort_timer.timeout.connect(set_friends)
    add_child(resort_timer)


func _on_close():
    Server.socket.received_stream_presence.disconnect(_on_stream_presence)


func _on_reconnect():
    Server.socket.closed.connect(_on_close)
    Server.socket.received_stream_presence.connect(_on_stream_presence)


func setup_signals():
    Notifications.on_unfriend.connect(_on_friend_remove)
    Notifications.on_new_friend.connect(_on_new_friend)
    for node in [left, right]:
        node.pressed.connect(_on_change_page.bind(node.name))


func _on_change_page(type: String):
    if type == "left":
        page -= 1
        set_friends()
    elif type == "right":
        page += 1
        set_friends()


func set_changer_opacity():
    right.disabled = page >= max_pages - 1
    right.modulate.a = 0.5 if page >= max_pages - 1 else 1.0
    left.disabled = page == 0
    left.modulate.a = 0.5 if page == 0 else 1.0


func get_friends():
    var res = await Server.rpc_call("get_friends")
    var friendlist = res["data"]
    for friend in friendlist["friends"]:
        friends[friend["userId"]] = Friend.new(friend)
    max_pages = ceili(friends.size() / 6.0)
    page = 0


func set_friends():
    var sorted_friends = friends.values()
    sorted_friends.sort_custom(
        func(a: Friend, b: Friend):
            if a.online != b.online:
                return a.online
            return a.level > b.level
    )

    var curr_friends = sorted_friends.slice(page * 6, (page + 1) * 6)
    for i in range(6):
        var friend = get_child(i)
        if i > curr_friends.size() - 1:
            friend.setup(null)
        else:
            friend.setup(curr_friends[i])


func _on_stream_presence(p_presence: NakamaRTAPI.StreamPresenceEvent):
    var should_resort = false

    for join in p_presence.joins:
        var friend = friends.get(join.user_id, null)
        if friend:
            friend.online = true
            should_resort = true

    for leave in p_presence.leaves:
        var friend = friends.get(leave.user_id, null)
        if friend:
            friend.online = false
            should_resort = true

    if should_resort:
        resort_timer.start()


func _on_new_friend(user_id: String):
    var res = await Server.rpc_call("get_new_friend", {"userId": user_id}, true)
    if res["success"]:
        var friend = Friend.new(res["data"])
        friends[user_id] = friend
        resort_timer.start()


func _on_friend_remove(user_id: String):
    friends.erase(user_id)
    set_friends()
