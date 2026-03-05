extends Control
class_name SpinReward

@onready var bg: NinePatchRect = %bg

var toggled: bool = false:
    set(value):
        toggled = value
        if toggled:
            bg.self_modulate = Color(1.4, 0.5, 0.5)
        else:
            bg.self_modulate = Color(1, 1, 1)


func setup(reward: Dictionary):
    match reward.type:
        "gold", "gems", "platinum":
            %image.texture = load("res://assets/scenes/spin/%s.png" % reward.type)
            %name.text = ctr.display_currency_amount_tooltip(reward.type, reward.amount)
        "potion":
            HttpService.load_potion( %image, "texture", reward.name, true)
            %name.text = ctr.get_potion_name(reward.name)
        "relic":
            HttpService.load_relic( %image, "texture", reward.name, )
            %name.text = ctr.get_relic_name(reward.name)
            %image.stretch_mode = 3
        "miscrit":
            var miscrit = Server.MiscritDict[int(reward.id)]
            HttpService.load_miscrit( %image, "texture", miscrit, 0, "miscrits")
            %name.text = miscrit.get_display_name(0)
            %image.expand_mode = 2

    %name.update()


func flash():
    var count = 0

    while count < 5:
        toggled = !toggled
        await get_tree().create_timer(0.2).timeout
        count += 1
