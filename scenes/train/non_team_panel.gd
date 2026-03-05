extends TextureRect
class_name NonTeamContainer

@export var filters: Filters
@export var filter_button: FilterButton

@onready var nonteam_container: VBoxContainer = $nonteam_container
@onready var all_ids: Array[int] = Server.Player.sort_miscrits().keys()
@onready var max_pages: int = ceili((all_ids.size() - Server.Player.team.size()) / 6.0)

@onready var up: Button = $"../up"
@onready var down: Button = $"../down"

var page = 0

func _ready() -> void :
    Server.Player.release_event.connect(_on_release)
    filters.on_filter.connect(_on_filter_update)

func _on_filter_update(skip: bool = false):
    if !skip:
        page = 0
    setup_nonteam()
    filter_button.set_count(filters.get_filter_count())

func _on_release():
    all_ids = Server.Player.sort_miscrits().keys()
    max_pages = ceili((all_ids.size() - Server.Player.team.size()) / 6.0)
    max_pages = max(max_pages, 1)


func set_changer_opacity():
    if page == 0:
        up.disable()
    else:
        up.enable()
    if page == max_pages - 1:
        down.disable()
    else:
        down.enable()

func change_page(direction):
    if direction == "down" and page < max_pages - 1:
        page += 1
        setup_nonteam()
    elif direction == "up" and page != 0:
        page -= 1
        setup_nonteam()


func filtered_miscrits():
    var ids = filters.get_filtered_miscrits(Server.Player.team)
    max_pages = ceili(ids.size() / 6.0)
    max_pages = max(max_pages, 1)
    return ids.slice(6 * page, 6 * page + 6)

func setup_nonteam():
    var ids = filtered_miscrits()
    set_changer_opacity()
    for i in range(12):
        nonteam_container.get_child(i).visible = false
    for i in range(6):
        if i > ids.size() - 1:
            nonteam_container.get_child(6 + i).visible = true
        else:
            var id = ids[i]
            var miscrit_container: TrainingMiscritContainer = nonteam_container.get_child(i)
            miscrit_container.update(Server.Player.miscrits[id])
            miscrit_container.visible = true
    owner.toggle_select()
