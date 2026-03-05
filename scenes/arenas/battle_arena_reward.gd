extends Control
class_name BattleArenaReward

@export var count: int

var received: bool
var reward: Dictionary

func setup(_received: bool, _reward: Dictionary):
    received = _received
    reward = _reward
    %check.visible = received
    %reward.visible = !received
    %rewardfull.visible = received


func _on_mouse_entered() -> void :
    %reward.modulate = Color(1.2, 1.2, 1.2)
    %rewardfull.modulate = Color(1.2, 1.2, 1.2)
    if reward.currency == "platinum" or reward.currency == "gems":
        UiManager.spawn_tooltip(tr("UBATTLE_ARENA_REWARD_WIN_X_BATTLES_TO_WIN_X_X") % [count, reward.amount, reward.currency.to_pascal_case()])
    elif reward.currency == "miscrit":
        var miscrit = Server.MiscritDict[int(reward.data.id)]
        UiManager.spawn_tooltip(tr("UBATTLE_ARENA_REWARD_WIN_MISCRIT") % [count, miscrit.get_display_name(0)])


func _on_mouse_exited() -> void :
    %reward.modulate = Color(1.0, 1.0, 1.0)
    %rewardfull.modulate = Color(1.0, 1.0, 1.0)
    UiManager.delete_tooltip()
