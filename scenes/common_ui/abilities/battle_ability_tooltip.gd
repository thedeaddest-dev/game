extends TextureRect
class_name BattleAbilityTooltip

var bg = load("res://assets/scenes/abilities/FightAbilityPopupNormal.png")
var bg_enc = load("res://assets/scenes/abilities/TrainingAbilityPopupEnchanted.png")

var arrow_bg = load("res://assets/scenes/abilities/ButtonArrowDownLightBlue.png")
var arrow_bg_enc = load("res://assets/scenes/abilities/ButtonArrowDownGold.png")

var attacks = ["Attack", "Heal", "Hot", "Poison", "Dot", "Bleed", "Block", "Disease"]
var additional_types = ["SI", "CI"]

@onready var enchant_text: MultiLineLabel = %enchant_text


func setup(ability: Ability, enchanted: bool, weakness: String, weakness_text: String):
    texture = bg_enc if enchanted else bg
    var desc = ability.get_display_desc()

    var ap = ability.ap
    var times = ability.times
    var turns = ability.turns
    if enchanted:
        if ability.enchant.has("ap"):
            ap += ability.enchant["ap"]
        elif ability.enchant.has("times"):
            times += ability.enchant["times"]
        elif ability.enchant.has("turns"):
            turns += ability.enchant["turns"]

    if attacks.has(ability.type) or additional_types.has(ability.type):
        %ap.text = ("%d" % ap)
        desc = desc.replace("%d fixed" % absi(ability.ap), "%d fixed" % absi(ap))
        desc = desc.replace("%d times" % absi(ability.times), "%d times" % absi(times))
        desc = desc.replace("%d turns" % absi(ability.turns), "%d turns" % absi(turns))
    else:
        %ap.text = "--"
        desc = desc.replace("%d" % absi(ability.ap), "%d" % absi(ap))

    if additional_types.has(ability.type) or !ability.ap:
        %ap.text = "--"

    %description.text = desc
    %description.update()

    var acc = ability.accuracy
    if enchanted and ability.enchant.has("accuracy"):
        acc += ability.enchant["accuracy"]

    if acc == 170:
        %acc.text = "--"
    else:
        %acc.text = "%d" % acc + "%"

    for node in [ %ap, %acc, %description]:
        node.add_theme_color_override(
            "font_outline_color", Color("#7E5A19") if enchanted else Color("#1D3347")
        )
    for node in [ %ap_label, %acc_label]:
        node.add_theme_color_override("font_color", Color("#7E5A19") if enchanted else Color.WHITE)

    enchant_text.add_theme_color_override("font_color", Color.WHITE if enchanted else Color("#7E5A19"))

    %arrow.visible = enchanted
    enchant_text.visible = enchanted

    if not weakness:
        %strong.visible = false
        %weak.visible = false
    elif "strong" in weakness:
        %strong.visible = true
        %weak.visible = false
        %strong_label.text = weakness_text
        %strong_label.update()
    elif "weak" in weakness:
        %weak.visible = true
        %strong.visible = false
        %weak_label.text = weakness_text
        %weak_label.update()

    if enchanted:
        enchant_text.text = ability.get_display_enchant_desc()
        enchant_text.update()

    custom_minimum_size = texture.get_size()
    size = texture.get_size()
