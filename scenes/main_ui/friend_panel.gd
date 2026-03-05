extends TextureButton

@export var is_online: bool = false

var friend: Friend
var tooltip: FriendTooltip
var tooltip_offset = Vector2(0, 10)
var check_timer: Timer
var pfp = preload("res://assets/scenes/main_ui/siloption_2.png")

func _ready() -> void :
    pivot_offset = size / 2
    setup_tooltip()

func _on_mouse_entered():
    modulate = Color(1.2, 1.2, 1.2)

func _on_mouse_exited():
    modulate = Color.WHITE

func setup_tooltip():
    mouse_entered.connect(_show_tooltip)

    var tooltip_scene = preload("res://scenes/main_ui/friend_tooltip.tscn")
    tooltip = tooltip_scene.instantiate()
    tooltip.visible = false
    tooltip.top_level = true
    add_child(tooltip)

    check_timer = Timer.new()
    check_timer.wait_time = 0.1
    check_timer.timeout.connect(_check_mouse_position)
    add_child(check_timer)


func _check_mouse_position():
    var mouse_pos = get_viewport().get_mouse_position()
    var button_rect = Rect2(global_position, size)
    var tooltip_rect = Rect2(tooltip.global_position, tooltip.size)

    if !button_rect.has_point(mouse_pos) and !tooltip_rect.has_point(mouse_pos):
        tooltip.visible = false
        check_timer.stop()


func _show_tooltip():
    if not friend:
        return
    tooltip.load_friend()
    tooltip.visible = true
    var button_top_center = Vector2(global_position.x + (size.x / 2), global_position.y)
    var tooltip_position = button_top_center
    tooltip_position.y -= (tooltip.size.y + tooltip_offset.y)
    tooltip_position.x -= tooltip.size.x / 2
    tooltip.global_position = tooltip_position
    check_timer.start()


func setup(_friend: Friend) -> void :
    friend = _friend
    HttpService.cancel_request_for_node( %avatar, "texture")

    if _friend:
        %username.text = friend.get_fname()
        %add_icon.visible = false
        %online.visible = friend.online
        %friend_text.text = ""
        %avatar.texture = pfp
        HttpService.load_avatar( %avatar, friend.user_id, friend)
        %level.visible = true
        %rank.text = "%d" % friend.level
        %rank.update()
        mouse_default_cursor_shape = Control.CURSOR_ARROW
        tooltip.setup(friend)
        self_modulate = Color(1.4, 1.4, 1.4)
        if mouse_entered.is_connected(_on_mouse_entered):
            mouse_entered.disconnect(_on_mouse_entered)
        if mouse_exited.is_connected(_on_mouse_exited):
            mouse_exited.disconnect(_on_mouse_exited)
        if pressed.is_connected(_on_add_friend):
            pressed.disconnect(_on_add_friend)
    else:
        %online.visible = false
        %avatar.texture = pfp
        %add_icon.visible = true
        %username.text = "UFRIEND_ADD"
        %friend_text.text = "UFRIEND_FRIEND"
        %level.visible = false
        self_modulate = Color.WHITE
        mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        if !mouse_entered.is_connected(_on_mouse_entered):
            mouse_entered.connect(_on_mouse_entered)
        if !mouse_exited.is_connected(_on_mouse_exited):
            mouse_exited.connect(_on_mouse_exited)
        if !pressed.is_connected(_on_add_friend):
            pressed.connect(_on_add_friend)

    tooltip.visible = false

func _on_add_friend():
    UiManager.add_node_to_ui(load("res://scenes/popup/add_friend.tscn").instantiate())
