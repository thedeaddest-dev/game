extends PopupMain
class_name SpinRewardPopup

signal done()
signal respin()

func setup(reward: Dictionary, metadata: Dictionary):
    match reward.type:
        "gold", "gems", "platinum":
            %image.texture = load("res://assets/scenes/spin/%s.png" % reward.type)
            %prize.text = tr("UDAILY_SPIN_YOUR_PRIZE") + ctr.display_currency_amount_tooltip(reward.type, reward.amount) + "!"
            Server.Player.set_prop(reward.type, Server.Player.get(reward.type) + reward.amount)
        "potion":
            HttpService.load_potion( %image, "texture", reward.name, true)
            %prize.text = tr("UDAILY_SPIN_YOUR_PRIZE") + ctr.get_potion_name(reward.name) + "!"
            var potion = Potion.new(metadata)
            Server.Player.update_inventory("potions", potion, reward.amount)
        "relic":
            HttpService.load_relic( %image, "texture", reward.name, )
            %prize.text = tr("UDAILY_SPIN_YOUR_PRIZE") + ctr.get_relic_name(reward.name) + "!"
            %image.stretch_mode = 3
            var relic = Relic.new(metadata)
            Server.Player.update_inventory("relics", relic, reward.amount)
        "miscrit":
            var miscrit = Server.MiscritDict[int(reward.id)]
            HttpService.load_miscrit( %image, "texture", miscrit, 0, "miscrits")
            %prize.text = tr("UDAILY_SPIN_YOUR_PRIZE") + miscrit.get_display_name(0) + "!"
            var new_miscrit = Server.Player.insert_miscrit(metadata)
            var popup: NewMiscrit = load("res://scenes/popup/new_miscrit.tscn").instantiate()
            popup.setup(new_miscrit, "new")
            Notifications.show_blocking_popup(popup)


func _on_spin_pressed() -> void :
    %spin.disable()
    %done.disable()
    super._on_exit_pressed()
    respin.emit()


func _on_done_pressed() -> void :
    %spin.disable()
    %done.disable()
    super._on_exit_pressed()
    done.emit()
