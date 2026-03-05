extends PopupMain
class_name ArenaSearching

signal cancelled(timed_out: bool)

const searching_messages = [
    "UARENA_SEARCHING_MESSAGE_1", 
    "UARENA_SEARCHING_MESSAGE_2", 
    "UARENA_SEARCHING_MESSAGE_3", 
    "UARENA_SEARCHING_MESSAGE_4", 
    "UARENA_SEARCHING_MESSAGE_5", 
    "UARENA_SEARCHING_MESSAGE_6", 
    "UARENA_SEARCHING_MESSAGE_7", 
    "UARENA_SEARCHING_MESSAGE_8", 
    "UARENA_SEARCHING_MESSAGE_9", 
    "UARENA_SEARCHING_MESSAGE_10"
]

@onready var searching_label = %searching
@onready var subtext_label = %subtext
@onready var progress_bar = %progress
@onready var icons_container = %icons

@export var disconnect_fail: bool = false

var message_index = 0
var message_timer = 0
var bar_timer = 0
var message_interval = 7.0
var bar_interval = 1.0

var max_search_time = 120.0
var elapsed_time = 0.0


class IconData:
    var sprite: Sprite2D
    var angle: float

    func _init(sprite_node: Sprite2D, initial_angle: float):
        sprite = sprite_node
        angle = initial_angle


var icons: Array[IconData] = []
var spinner_radius = Vector2(200, 50)
var spin_speed = 0.03
var num_icons = 6
var spinner_center: Vector2
var timed_out: bool = false
var failed: bool = false

func setup(duel: bool = false, accept: bool = false):
    if duel:
        searching_label.text = "Accepting Duel Request..." if accept else tr("UARENA_SEARCHING_REQUESTING_DUEL")
        progress_bar.visible = false
        subtext_label.visible = false


func _ready():
    super._ready()
    modulate = Color(1.2, 1.2, 1.2)
    subtext_label.text = tr(searching_messages[0])
    searching_label.text = tr("UARENA_SEARCHING_SEARCHING")
    progress_bar.value = 100

    spinner_center = icons_container.size / 2
    %timer.start(max_search_time)

    for i in range(num_icons):
        var icon = Sprite2D.new()
        icon.texture = load("res://assets/scenes/common/elements/" + str(i + 1) + "_huge.png")

        icon.scale = Vector2(0.9, 0.9)

        var initial_angle = i * (PI * 2 / num_icons)
        var icon_data = IconData.new(icon, initial_angle)

        var pos_x = cos(initial_angle) * spinner_radius.x + spinner_center.x
        var pos_y = sin(initial_angle) * spinner_radius.y + spinner_center.y
        icon.position = Vector2(pos_x, pos_y)

        icon.centered = true

        icons.append(icon_data)
        icons_container.add_child(icon)


func show_x(unknown: bool = false):
    %timer.stop()
    if not unknown:
        searching_label.text = tr("UARENA_SEARCHING_FRIEND_NOT_ONLINE")
    else:
        searching_label.text = tr("UARENA_SEARCHING_PLAYER_NOT_ONLINE")
    subtext_label.text = tr("UARENA_SEARCHING_PLEASE_TRY_LATER")
    progress_bar.visible = false
    icons_container.visible = false
    %x.visible = true


func _process(delta: float):
    if failed:
        return

    elapsed_time += delta
    message_timer += delta
    if message_timer >= message_interval:
        message_timer = 0
        fade_message()

    bar_timer += delta
    if bar_timer >= 0.01:
        bar_timer = 0
        var progress = progress_bar.value - 0.01
        progress_bar.value = max(0.0, progress)

    for icon_data in icons:
        icon_data.angle += spin_speed * delta * 120.0

        var new_x = cos(icon_data.angle) * spinner_radius.x + spinner_center.x
        var new_y = sin(icon_data.angle) * spinner_radius.y + spinner_center.y
        icon_data.sprite.position = Vector2(new_x, new_y)

        var y_pos = sin(icon_data.angle)
        var scale_base = 0.9
        var scale_variation = 0.3
        var scale_factor = scale_base + (y_pos * scale_variation)
        icon_data.sprite.scale = Vector2(scale_factor, scale_factor)

    var sorted_icons = icons.duplicate()
    sorted_icons.sort_custom( func(a, b): return a.sprite.position.y < b.sprite.position.y)

    for icon_data in sorted_icons:
        icons_container.move_child(icon_data.sprite, -1)


func fade_message():
    var tween = create_tween()
    tween.tween_property(subtext_label, "modulate", Color(1, 1, 1, 0), 0.5)
    tween.tween_callback(change_message)
    tween.tween_property(subtext_label, "modulate", Color(1, 1, 1, 1), 0.5)


func change_message():
    message_index = (message_index + 1) % searching_messages.size()
    subtext_label.text = tr(searching_messages[message_index])


func _on_search_timeout():
    %timer.stop()
    subtext_label.text = tr("UARENA_SEARCHING_COULDNT_FIND")
    %icons.visible = false
    timed_out = true
    if disconnect_fail:
        Server.socket.close()

func _on_cancel_pressed():
    %cancel.disable()
    cancelled.emit(timed_out)
    super._on_exit_pressed()


func _on_timer_timeout() -> void :
    failed = true
    _on_search_timeout()
