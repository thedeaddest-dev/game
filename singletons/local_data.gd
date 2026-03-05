extends Node
var one_time_events: Array = []
var previous_location_id: int = 1
var username: String = ""

const allowed_one_time_events: Array[String] = ["vi_intro_nox_talk"]

signal one_time_events_changed

func _ready():
    DirAccess.make_dir_absolute("user://local_data/")

func load_user_local_data(_username: String) -> void :
    username = _username
    var local_data_path: String = "user://local_data/%s.json" % username
    if FileAccess.file_exists(local_data_path):
        var file = FileAccess.open(local_data_path, FileAccess.READ)
        var content = file.get_as_text()
        file.close()
        var data = JSON.parse_string(content)
        if data:
            one_time_events = data.get("one_time_events", [])
            previous_location_id = data.get("previous_location_id", 1)
        else:
            push_error("Failed to parse JSON: %s" % data)

func save_user_local_data():
    var local_data_path: String = "user://local_data/%s.json" % username
    var file = FileAccess.open(local_data_path, FileAccess.WRITE)
    var local_data: Dictionary = {"one_time_events": one_time_events, "previous_location_id": previous_location_id}

    file.store_string(JSON.stringify(local_data))
    file.close()

func add_one_time_event(event_name: String):
    if not event_name in allowed_one_time_events:
        return
    if event_name in one_time_events:
        one_time_events_changed.emit()
        return

    one_time_events.append(event_name)
    one_time_events_changed.emit()

    save_user_local_data()

func update_previous_location_id(new_id: int):
    if Utils.is_travel_agency_location(previous_location_id) and Utils.is_travel_agency_location(new_id):
        return
    previous_location_id = new_id

    save_user_local_data()
