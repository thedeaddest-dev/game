extends NinePatchRect
class_name DailyQuestCard

var quest: DailyQuest

func setup(_quest: DailyQuest):
    quest = _quest
    %description.text = quest.get_display_desc()
    %description.update()
    %icon.texture = load("res://assets/achievements/%s.png" % quest.id)
    %reward_icon.texture = load("res://assets/scenes/common/currency_%s.png" % quest.reward)
    %reward_count.text = "%s" % quest.amount
    %progress_bar.value = quest.progress
    %progress_bar.max_value = quest.count

func update(progress: int):
    quest.progress = progress
    %progress_bar.value = progress

func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip(tr("UQUESTS_PROGRESS") % [quest.progress, quest.count])


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
