@icon("res://addons/GodotPlayGameServices/assets/icons/events_client.svg")
class_name PlayGamesEventsClient extends Node







signal events_loaded(events: Array[PlayGamesEvent])




signal events_loaded_by_ids(events: Array[PlayGamesEvent])

func _ready() -> void :
    _connect_signals()








func increment_event(event_id: String, increment_amount: int) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.incrementEvent(event_id, increment_amount)







func load_events(force_reload: bool) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadEvents(force_reload)








func load_events_by_ids(force_reload: bool, event_ids: Array[String]) -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.loadEventsByIds(force_reload, event_ids)

func _connect_signals() -> void :
    if GodotPlayGameServices.android_plugin:
        GodotPlayGameServices.android_plugin.eventsLoaded.connect(_on_events_loaded)
        GodotPlayGameServices.android_plugin.eventsLoadedByIds.connect(_on_events_loadeds_by_ids)

func _on_events_loaded(json_data: String) -> void :
    events_loaded.emit(_parse_events(json_data))

func _on_events_loadeds_by_ids(json_data: String) -> void :
    events_loaded.emit(_parse_events(json_data))

func _parse_events(json_data: String) -> Array[PlayGamesEvent]:
    var safe_array: = GodotPlayGameServices.json_marshaller.safe_parse_array(json_data)
    var events: Array[PlayGamesEvent] = []
    for dictionary: Dictionary in safe_array:
        events.append(PlayGamesEvent.new(dictionary))
    return events
