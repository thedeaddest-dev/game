extends PopupMain
class_name DailyQuests

var quests: Array[DailyQuest]
var time_left: int
var completed_quest = {
  "id": 98, 
  "aid": -1, 
  "desc": "Complete all the other tasks", 
  "count": 6, 
  "reward": "gems", 
  "amount": 5, 
};

func _ready() -> void :
    super._ready()
    load_info()

func load_info() -> void :
    var res = await Server.rpc_call("get_daily_quests", {}, true)
    if not res["success"]:
        await Main.show_popup(tr("UDAILY_QUESTS_FAILED"))
        super._on_exit_pressed()
        return

    time_left = res["data"].time_left
    %timer.start(1)

    var progress = 0
    for quest in res["data"].quests:
        var curr_quest: DailyQuest = DailyQuest.new(quest)
        quests.push_back(curr_quest)
        if curr_quest.count == curr_quest.progress:
            progress += 1

    var idx = 0
    for node in %page1.get_children():
        node.setup(quests[idx])
        idx += 1

    for node in %page2.get_children():
        node.setup(quests[idx])
        idx += 1

    if Server.Player.daily_quest_progress < 6:
        if progress == 6:
            Notifications.show_notification({"notif": {"persistent": false}, "data": {"quest": completed_quest, "progress": 6}, "type": "daily_quest"})
        elif Server.Player.daily_quest_progress != progress:
            Server.Player.daily_quest_progress = progress
            Server.Player.update_balance()
            Server.Player.quest_progressed.emit()

    var completed: DailyQuestCard = %page2.get_child(-1)
    completed.update(min(Server.Player.daily_quest_progress, 6))

    %page1.visible = true
    %page2.visible = true
    %progress.visible = false


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_timer_timeout() -> void :
    if time_left <= 0:
        await load_info()
        return
    %time_left.visible = true
    time_left -= 1
    %time_left.text = tr("UDAILY_QUESTS_TIME_REMAINING") % Utils.format_time_left_small(time_left)
