extends DefaultTextureButton
class_name SideButton

@export var type: String = "quests"
@onready var live_node = get_node("live")

var curr_day: int

func _ready():
    super._ready()
    %progress.visible = type == "quests"

    match type:
        "quests":
            curr_day = Utils.get_utc_day()
            %text.text = "USIDEBUTTON_DAILY_QUESTS"
        "announcement":
            %progress.visible = false
            %completed.visible = false
            %text.visible = false
        "campaign":
            %text.position.y += 10
            %text.text = "USIDEBUTTON_CAMPAIGN"
            %text.visible = true
            %text.add_theme_font_size_override("font_size", 16)
        "global_boss":
            %text.text = "USIDEBUTTON_GLOBAL_BOSS"
            %text.add_theme_font_size_override("font_size", 16)
        "event":
            live_node.position.y = 50
            %text.text = ""
        _:
            pass

func set_global_boss_live(live: bool):
    if live:
        %text.position.y = 40
        live_node.visible = true
        UiTweenAnimator.node_flashing(live_node, 1.9)
        if not self.pressed.is_connected(stop_live_node_flashing):
            self.pressed.connect(stop_live_node_flashing, CONNECT_ONE_SHOT)
    else:
        %text.position.y = 45
        live_node.visible = false
        stop_live_node_flashing()
        if self.pressed.is_connected(stop_live_node_flashing):
            self.pressed.disconnect(stop_live_node_flashing)

func stop_live_node_flashing():
    UiTweenAnimator.stop_node_flashing(live_node)

func login_ready():
    %timer.stop()
    match type:
        "quests":
            Server.Player.quest_progressed.connect(update_progress)
            if !ctr.locale_changed.is_connected(update_progress):
                ctr.locale_changed.connect(update_progress)
            update_progress()
            %timer.start(60)
        "global_boss":
            var gb_end = DataService.get_cache_key("gb")
            var ended = gb_end < Time.get_unix_time_from_system()
            set_global_boss_live( !ended)
        "event":
            var event_end = DataService.get_cache_key("event")
            var ended = event_end < Time.get_unix_time_from_system()
            var closed = (event_end + 7 * 24 * 60 * 60) < Time.get_unix_time_from_system()
            visible = !closed
            set_global_boss_live( !ended)
        _:
            pass

func update_progress():
    if not is_instance_valid(Server.Player):
        return
    %completed.visible = Server.Player.daily_quest_progress >= 6
    %progress.visible = Server.Player.daily_quest_progress < 6
    %progress.text = tr("USIDEBUTTON_DAILY_QUESTS_PROGRESS") % [6 - Server.Player.daily_quest_progress]


func _on_timer_timeout() -> void :
    if Utils.get_utc_day() != curr_day and Server.Player:
        Server.Player.daily_quest_progress = 0
        update_progress()
    curr_day = Utils.get_utc_day()
