extends Control

@export var wins: int

func setup(reward: Dictionary, curr_wins: int):
    %wins.text = tr("UARENA_REWARD_X_WINS" if wins > 1 else "UARENA_REWARD_1_WIN") % wins
    %check.visible = curr_wins >= wins

    match reward.currency:
        "platinum", "gold", "gems":
            %icon.texture = load("res://assets/scenes/common/%s_small.png" % reward.currency)
            %name.text = ctr.display_currency_amount_tooltip(reward.currency, reward.amount)
        "common_pack":
            %icon.texture = load("res://assets/scenes/common/common_pack.png")
            %name.text = ctr.get_currency_text(reward.currency)
        "miscrit":
            var miscrit = Server.MiscritDict[int(reward.data.id)]
            HttpService.load_miscrit( %icon, "texture", miscrit, 0, "avatars")
            %name.text = miscrit.get_display_name(0)

    %name.update()
