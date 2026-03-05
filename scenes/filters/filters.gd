extends Control
class_name Filters

@export var breed: bool = false

@onready var element_icons = %elements.get_children()
@onready var rarity_buttons = %rarity.get_children()
@onready var relic_buttons = %relics.get_children()
@onready var choices = %choices.get_children()

var all_ids = []
var relics = []
var rarities = []
var curr: Array[int] = []
var elements = []
var search: String
var red_speed: bool = false
var green_speed: bool = false
var rating_s: bool = false
var rating_b: bool = false
var fav: bool = false

signal on_filter(skip: bool)

func _ready():
    all_ids = Server.Player.sort_miscrits().keys()
    if breed:
        all_ids = Server.Player.filter_miscrits(1)

    for icon in element_icons:
        icon.gui_input.connect(_on_element_pressed.bind(icon.name))

    for rarity in rarity_buttons:
        if rarity.name == "None":
            continue
        rarity.pressed.connect(_on_rarity_pressed.bind(rarity.name))

    for relic in relic_buttons:
        relic.pressed.connect(_on_relic_pressed.bind(relic.name))

    Server.Player.changed.connect(update_state)

    %reset_elements.disable()
    %reset.disable()


func update_state(type: String, _value: Variant):
    if type in ["team", "miscrits"]:
        all_ids = Server.Player.sort_miscrits().keys()
        if breed:
            all_ids = Server.Player.filter_miscrits(1)
        on_filter.emit(true)

func update_reset_button():
    if elements.size():
        %reset_elements.enable()
    else:
        %reset_elements.disable()

func _on_element_pressed(input: InputEvent, _name: String):
    if not input is InputEventMouseButton:
        return

    if input.button_index != MOUSE_BUTTON_LEFT or !input.pressed:
        return

    if elements.has(_name):
        elements.erase(_name)
    else:
        elements.append(_name)

    for icon in element_icons:
        icon.dim = !elements.has(icon.name)
        icon.update()

    update_reset_button()
    on_filter.emit()

func _on_rarity_pressed(_rarity: String):
    if rarities.has(_rarity):
        rarities.erase(_rarity)
    else:
        rarities.append(_rarity)

    for rarity in rarity_buttons:
        if rarities.has(rarity.name):
            rarity.toggle_on()
        else:
            rarity.toggle_off()

    on_filter.emit()

func _on_relic_pressed(_relic: String):
    var count = int(_relic)

    if relics.has(count):
        relics.erase(count)
    else:
        relics.append(count)

    for relic in relic_buttons:
        if relics.has(int(relic.name)):
            relic.toggle_on()
        else:
            relic.toggle_off()

    on_filter.emit()

func _on_reset_elements_pressed(emit: bool = false) -> void :
    elements = []

    for icon in element_icons:
        icon.dim = true
        icon.update()

    on_filter.emit()
    update_reset_button()

func filter_elements():
    if elements.size() == 0:
        return curr

    var filtered_ids: Array[int] = []
    for miscrit_id in curr:
        var miscrit = Server.Player.miscrits[miscrit_id]
        for element in elements:
            if element == "Dual" and miscrit.metadata.dual:
                filtered_ids.append(miscrit_id)
                break
            elif element in miscrit.metadata.element:
                filtered_ids.append(miscrit_id)
                break

    return filtered_ids

func filter_rarities():
    if rarities.size() == 0:
        return curr

    var filtered_ids: Array[int] = []
    for miscrit_id in curr:
        var miscrit = Server.Player.miscrits[miscrit_id]
        for rarity in rarities:
            if rarity == miscrit.metadata.rarity:
                filtered_ids.append(miscrit_id)

    return filtered_ids

func filter_relics():
    if relics.size() == 0:
        return curr

    var filtered_ids: Array[int] = []
    for miscrit_id in curr:
        var miscrit = Server.Player.miscrits[miscrit_id]
        for relic in relics:
            if relic == miscrit.relic_count:
                filtered_ids.append(miscrit_id)

    return filtered_ids

func filter_text():
    if search.length() == 0:
        return curr

    var filtered_ids: Array[int] = []
    var needle = search.to_lower()
    for miscrit_id in curr:
        var miscrit = Server.Player.miscrits[miscrit_id]
        if miscrit.get_name().to_lower().contains(needle) or miscrit.metadata.names[0].to_lower().contains(needle):
            filtered_ids.append(miscrit_id)

    return filtered_ids

func filter_speed():
    if not red_speed and not green_speed:
        return curr

    var filtered_ids: Array[int] = []
    for miscrit_id in curr:
        var miscrit = Server.Player.miscrits[miscrit_id]
        if red_speed and miscrit.spd == 1:
            filtered_ids.append(miscrit_id)
        if green_speed and miscrit.spd == 3:
            filtered_ids.append(miscrit_id)

    return filtered_ids

func filter_rating():
    if not rating_b and not rating_s:
        return curr

    var filtered_ids: Array[int] = []
    for miscrit_id in curr:
        var miscrit = Server.Player.miscrits[miscrit_id]
        if rating_s and miscrit.get_rating_sum() == 18:
            filtered_ids.append(miscrit_id)
        if rating_b and miscrit.get_rating_sum() <= 14:
            filtered_ids.append(miscrit_id)

    return filtered_ids

func filter_favorites():
    if not fav:
        return curr

    return curr.filter( func(id: int): return Server.Player.miscrits[id].fav)

func get_filter_count():
    var count = 0
    count += elements.size()
    count += rarities.size()
    count += relics.size()
    count += 1 if search.length() else 0
    count += 1 if red_speed else 0
    count += 1 if green_speed else 0
    count += 1 if rating_s else 0
    count += 1 if rating_b else 0
    count += 1 if fav else 0
    return count

func get_filtered_miscrits(my_team: Array):
    curr = all_ids.filter( func(id): return id not in my_team)
    curr = filter_elements()
    curr = filter_rarities()
    curr = filter_relics()
    curr = filter_text()
    curr = filter_favorites()
    curr = filter_speed()
    curr = filter_rating()

    var count = get_filter_count()
    %reset.text = tr("UFILTERS_RESET_FILTERS_AMOUNT") % count

    if count:
        %reset.enable()
    else:
        %reset.disable()

    return curr


func _on_rarity_none_pressed(emit: bool = true) -> void :
    rarities = []
    for rarity in rarity_buttons:
        rarity.toggle_off()

    if emit:
        on_filter.emit()


func _on_search_input_text_changed(new_text: String) -> void :
    search = new_text
    on_filter.emit()

func _on_favorite_toggled(toggled_on: bool) -> void :
    fav = toggled_on
    on_filter.emit()

func _on_filter_choice_on_toggle(type: String, val: String, on: bool) -> void :
    if type == "Speed" and val == "Red":
        red_speed = on
    elif type == "Speed" and val == "Green":
        green_speed = on
    elif type == "Rating" and val == "S+":
        rating_s = on
    elif type == "Rating" and val == "B+":
        rating_b = on

    on_filter.emit()

func reset_all():
    elements = []
    rarities = []
    relics = []
    search = ""
    red_speed = false
    green_speed = false
    rating_s = false
    rating_b = false
    fav = false

    %favorite.button_pressed = false
    %search_input.text = ""
    _on_reset_elements_pressed(false)
    _on_rarity_none_pressed(false)
    update_reset_button()

    for node in choices:
        node.toggle_off()

    for node in relic_buttons:
        node.toggle_off()

    on_filter.emit()
