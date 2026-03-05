extends TextureRect
class_name AbilityTooltip

var bg = load("res://assets/scenes/abilities/TrainingAbilityPopupNormal.png")
var bg_enc = load("res://assets/scenes/abilities/TrainingAbilityPopupEnchanted.png")
var bg_pedia = load("res://assets/scenes/miscripedia/MiscripediaAbilityPopupNormal.png")

var arrow_bg = load("res://assets/scenes/abilities/ButtonArrowDownLightBlue.png")
var arrow_bg_enc = load("res://assets/scenes/abilities/ButtonArrowDownGold.png")

var attacks = ["Attack", "Heal", "Hot", "Poison", "Dot", "Bleed", "Block", "Disease"]
var additional_types = ["SI", "CI"]

@onready var enchant_text: MultiLineLabel = %click_to_enchant


func setup(ability: Ability, enchanted: bool, miscripedia: bool = false):
    var font_color: Color = Color.WHITE
    var font_outline_color: Color = Color.WHITE
    var desc = ability.get_display_desc()

    if miscripedia:
        texture = bg_pedia
        %arrow.visible = false
        font_color = Color("#672909")
        font_outline_color = Color("#672909")
        %description.position.x = 11
        %description.max_width = 210
    else:
        texture = bg_enc if enchanted else bg
        %arrow.texture = arrow_bg_enc if enchanted else arrow_bg
        enchant_text.visible = true
        font_color = Color("#7E5A19") if enchanted else Color.WHITE
        font_outline_color = Color("#7E5A19") if enchanted else Color("#1D3347")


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

    if ability.max_uses:
        if !desc.ends_with("."):
            desc += "."
        desc += " Max %d uses." % ability.max_uses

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
        node.add_theme_color_override("font_outline_color", font_outline_color)
    for node in [ %ap_label, %acc_label]:
        node.add_theme_color_override("font_color", font_color)

    enchant_text.add_theme_color_override("font_color", Color.WHITE if enchanted else Color("#7E5A19"))
    if not enchanted:
        enchant_text.text = tr("UABILITY_TOOLTIP_CLICK_TO_ENCHANT")
    else:
        enchant_text.text = ability.get_display_enchant_desc()

    if miscripedia:
        enchant_text.text = ability.get_display_enchant_desc()
        enchant_text.add_theme_color_override("font_color", Color.WHITE)
        enchant_text.add_theme_color_override("font_outline_color", Color("#672909"))
        enchant_text.add_theme_constant_override("outline_size", 6)
        enchant_text.position.y = 144

    enchant_text.update()
