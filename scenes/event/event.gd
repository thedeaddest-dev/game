extends PopupMain
class_name Event

@onready var left = %left
@onready var right = %right
@onready var grid = %items

var curr_items = []
var time_left: int = -1

var page: int = 0:
    set(value):
        page = value
        set_changer_opacity()

var max_pages: int = 0:
    set(value):
        max_pages = value
        set_changer_opacity()


func _ready():
    super._ready()
    for node in [ %left, %right]:
        node.pressed.connect(_on_changer_pressed.bind(node.name))
    %event.login_ready()
    setup()

func set_changer_opacity():
    left.modulate.a = 1.0 if page >= 1.0 else 0.3
    right.modulate.a = 1.0 if page < max_pages - 1 else 0.3
    left.disabled = false if page >= 1 else true
    right.disabled = false if page < max_pages - 1 else true


func _on_changer_pressed(direction: String):
    if direction == "left" and page >= 1:
        page -= 1
        display_items()
    elif direction == "right" and page < max_pages - 1:
        page += 1
        display_items()


func setup():
    curr_items = await get_items("event_shop")
    if curr_items.size() == 0:
        return
    %progress.visible = false
    max_pages = ceili(curr_items.size() / 9.0)
    display_items()

func display_items():
    clear_items()
    for curr in curr_items.slice(page * 6, (page + 1) * 6):
        var item = Item.new(curr)
        var event_item: EventItem = load("res://scenes/event/event_item.tscn").instantiate()
        grid.add_child(event_item)
        event_item.setup(item)

func get_items(_type) -> Array:
    var res = await Server.rpc_call("get_event_shop")
    if not res["success"]:
        Main.show_popup("Failed to get event data")
        return []
    time_left = res.data["time_left"]
    %cap.text = "Limit: %d/350" % res.data["cap"]
    return res.data["items"]


func clear_items():
    for item in grid.get_children():
        item.queue_free()


func _on_timer_timeout() -> void :
    if time_left == -1:
        %time_left.text = ""
        return
    if time_left >= 0:
        time_left -= 1
        %time_left.text = "Time Left: %s" % Utils.format_time_left(time_left)
    else:
        %time_left.text = "Event Ended!"


func _on_info_pressed() -> void :
    UiManager.add_node_to_ui(load("res://scenes/event/event_system.tscn").instantiate())
