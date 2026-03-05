extends PopupMain
class_name WishingWellPopup


func setup(reward: String, amount: int, vi: bool = false):
    SoundManager.play_once("world_sfx/wishing_well")
    %icon.texture = load("res://assets/scenes/common/%s_small.png" % reward)
    %amount.text = ctr.display_currency_amount_tooltip(reward, amount) + "!"
    Server.Player.set_prop(reward, Server.Player.get(reward) + amount)

    if vi:
        %message.text = "The Community Chest has granted you a reward!"


func _on_exit_pressed() -> void :
    super._on_exit_pressed()
