extends PopupMain
class_name DailyQuestPopup

func setup(_notif: Variant, data: Dictionary):
    var quest: DailyQuest = DailyQuest.new(data.quest)
    %description.text = quest.get_display_desc()
    %icon.texture = load("res://assets/achievements/%s.png" % quest.id)
    %reward_count.text = "%s" % quest.amount
    %reward_icon.texture = load("res://assets/scenes/common/currency_%s.png" % quest.reward)
    Server.Player.daily_quest_progress = data.progress
    Server.Player.update_balance()
    Server.Player.quest_progressed.emit()

func _on_okay_pressed() -> void :
    super._on_exit_pressed()

func _on_close_pressed() -> void :
    super._on_exit_pressed()
