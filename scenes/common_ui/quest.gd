extends NinePatchRect
class_name Quest

var achievement: Achievement

func setup(_achievement: Achievement, from = "miscripedia"):
    achievement = _achievement

    %icon.texture = load("res://assets/achievements/%s.png" % achievement.id)
    %name.text = achievement.get_display_name()
    %name.update()
    %description.text = achievement.get_display_desc()

    if from != "miscripedia":
        %checkmark.visible = false
        %title_text.text = tr("UQUESTS_QUEST_COMPLETED_HEADER" if achievement.completed else "UQUESTS_QUEST_HEADER")
        %title.size.x = 198 if achievement.completed else 100
        %progress.visible = !achievement.completed
        %completed.visible = achievement.completed
        %reward_container.visible = achievement.completed

    %reward_count.text = "%d" % achievement.amount
    %reward_icon.texture = load("res://assets/scenes/common/currency_%s.png" % [achievement.currency])

    %progress_bar.max_value = achievement.count
    %progress_bar.value = achievement.progress


func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip(tr("UQUESTS_PROGRESS") % [achievement.progress, achievement.count])


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
