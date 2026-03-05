extends PopupMain

@onready var can_be_found_grid: GridContainer = %can_be_found_grid
@onready var can_not_be_found_grid: GridContainer = %can_not_be_found_grid
@onready var heading: Label = $bg / popup / title / heading
@onready var title: NinePatchRect = $bg / popup / title

const custom_names: Dictionary = {
    "Mansion": {
        1: "Mansion Exterior", 
        2: "Mansion Ground Floor", 
        3: "Mansion 2nd Floor", 
        4: "Mansion Middle Room", 
        5: "Mansion Right Room", 
        6: "Mansion Left Room"
    }, 
    "Cave": {
        1: "Cave Entrance Area", 
        2: "The Hole Area", 
        3: "Lost Treasure Area", 
        4: "Ice Cavern Area"
    }, 
    "Hidden Forest": {
        1: "Hidden Forest"
    }, 
    "Moon": {
        1: "Moon of the Miscria", 
        2: "Cave of the Moon"
    }, 
    "Shack": {
        1: "Shack 1st Floor", 
        2: "Shack 2nd Floor", 
        3: "Shack Basement", 
        4: "Shack Lower Basement"
    }
}

func get_day():
    var date = Time.get_datetime_dict_from_unix_time(Time.get_unix_time_from_system())
    return date["weekday"]

func process_title(location: String, area: int) -> void :
    if location in custom_names:
        if area in custom_names[location]:
            set_title(custom_names[location][area])
            return

    set_title("%s Area %s" % [location, area])

func set_title(new_text: String):
    heading.text = new_text
    await heading.item_rect_changed
    title.size.x = heading.size.x + 35

func setup(location: String, area: int) -> void :
    var day = get_day()
    process_title(location, area)
    var miscrits_data = Server.Miscrits
    for miscrit in miscrits_data:
        if location in miscrit.locations:
            if str(area) not in miscrit.locations[location]:
                continue
            var days = miscrit.locations[location][str(area)]
            days = days.map( func(d): return int(d))
            var node: LocationAvatar = load("res://scenes/popup/location_capturable_info/location_avatar.tscn").instantiate()
            node.setup(miscrit)
            if days.size() == 0:
                can_be_found_grid.add_child(node)
            elif days.has(day):
                can_be_found_grid.add_child(node)
            else:
                can_not_be_found_grid.add_child(node)
