extends Control
class_name DailyArenaReward

@export var wins: int

var reward: Dictionary
var tooltip: String

func setup(_reward: Dictionary):
    reward = _reward
    %wins.text = tr("UARENA_REWARD_X_WINS" if wins > 1 else "UARENA_REWARD_1_WIN") % wins
    if reward.currency == "potion":
        tooltip = ctr.get_potion_name(reward.data.name)
        HttpService.load_potion( %icon, "texture", reward.data.name)
    elif reward.currency == "platinum":
        tooltip = ctr.display_currency_amount_tooltip(reward.currency, reward.amount)
        %icon.texture = load("res://assets/scenes/common/currency_platinum.png")
    elif reward.currency == "gems":
        tooltip = ctr.display_currency_amount_tooltip(reward.currency, reward.amount)
        %icon.texture = load("res://assets/scenes/common/currency_gems.png")

func _on_icon_mouse_entered() -> void :
    %icon.modulate = Color(1.2, 1.2, 1.2)
    UiManager.spawn_tooltip(tooltip)

func _on_icon_mouse_exited() -> void :
    %icon.modulate = Color(1.0, 1.0, 1.0)
    UiManager.delete_tooltip()
