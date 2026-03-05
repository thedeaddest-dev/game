extends TextureButton
class_name BattleAbilityButton

@export var enchanted: bool = false

@onready var name_label: MultiLineLabel = %name
@onready var recharge_label: TextureRect = %recharging
@onready var recharge_text: Label = %count

var bg = preload("res://assets/scenes/abilities/v2/AbilityButtonV2Default.png")
var bg_hover = preload("res://assets/scenes/abilities/v2/AbilityButtonV2Hover.png")
var bg_pressed = preload("res://assets/scenes/abilities/v2/AbilityButtonV2Pressed.png")

var enc_bg = preload("res://assets/scenes/abilities/v2/AbilityButtonV2EnchantedDefault.png")
var enc_bg_hover = preload("res://assets/scenes/abilities/v2/AbilityButtonV2EnchantedHover.png")
var enc_bg_pressed = preload("res://assets/scenes/abilities/v2/AbilityButtonV2EnchantedPressed.png")

var recharge_bg = preload("res://assets/scenes/abilities/v2/DefaultRechargingTextContainer.png")
var enc_recharge_bg = preload("res://assets/scenes/abilities/v2/EnchantedRechargingTextContainer.png")

var max_use_bg = preload("res://assets/scenes/abilities/v2/maxuses.png")
var max_use_enc = preload("res://assets/scenes/abilities/v2/maxuses_enchant.png")

var miscrit: PlayerMiscrit
var ability: Ability

var tween: Tween
var tooltip: TextureRect
var tooltip_offset = Vector2(0, 10)

var down_texture


func _ready():
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    pivot_offset = size / 2
    mouse_entered.connect(_show_tooltip)
    mouse_exited.connect(_hide_tooltip)

    var tooltip_scene = preload("res://scenes/common_ui/abilities/battle_ability_tooltip.tscn")
    tooltip = tooltip_scene.instantiate()
    tooltip.visible = false
    tooltip.top_level = true
    add_child(tooltip)


func _show_tooltip():
    SoundManager.play_once("ui/button_roll")
    modulate = Color(1.2, 1.2, 1.2)
    tooltip.visible = true
    var button_top_center = Vector2(global_position.x + (size.x / 2), global_position.y)
    var tooltip_position = button_top_center
    tooltip_position.y -= (tooltip.size.y + tooltip_offset.y)
    tooltip_position.x -= tooltip.size.x / 2
    tooltip.global_position = tooltip_position


func _hide_tooltip():
    modulate = Color(1, 1, 1)
    tooltip.visible = false


func setup(_ability: Ability, _miscrit: BattleMiscrit, opp: BattleMiscrit):
    miscrit = _miscrit
    ability = _ability
    name_label.text = ability.get_display_name().to_upper()
    enchanted = _miscrit.enchants.has(ability.id)
    %icon.setup(ability.get_icon())
    var weakness_text: String = ""
    var weakness: String = ""

    if opp.weak_against(ability.element) and !opp.negated:
        weakness_text = tr("GBATTLE_ABILITY_STRONG_AGAINST") % Utils.slash_element(opp.metadata.element)
        weakness = "strong"
    elif (
        Constants.element_weakness.get(ability.element, "None") in opp.metadata.element
        and !miscrit.negated
    ):
        weakness_text = tr("GBATTLE_ABILITY_WEAK_AGAINST") % Utils.slash_element(opp.metadata.element)
        weakness = "weak"

    tooltip.setup(ability, enchanted, weakness, weakness_text)
    %shine.visible = enchanted

    if enchanted:
        texture_normal = enc_bg
        texture_hover = enc_bg_hover
        texture_pressed = enc_bg_pressed
        %recharging.texture = enc_recharge_bg
        name_label.add_theme_color_override("font_outline_color", Color("#401302"))
    else:
        texture_normal = bg
        texture_hover = bg_hover
        texture_pressed = bg_pressed
        %recharging.texture = recharge_bg
        name_label.add_theme_color_override("font_outline_color", Color("#1D3347"))

    name_label.update()

    set_state()

func set_max_uses():
    if ability.max_uses:
        %maxusebg.visible = true
        %maxusebg.texture = max_use_enc if enchanted else max_use_bg
        %maxuses.text = "%d" % ability.max_uses
        %maxuses.add_theme_color_override("font_outline_color", Color("#401302") if enchanted else Color("#1D3347"))
    else:
        %maxusebg.visible = false

func _on_click():
    SoundManager.play_once("ui/button_click")
    _hide_tooltip()


func do_recharge(cooldown: int):
    if cooldown:
        disabled = true
        ability.recharge = cooldown
        if ability.max_uses:
            ability.max_uses -= 1
            if ability.max_uses == 0:
                ability.recharge = -1
        set_state()


func do_special_recharge(miss: bool):

    if ability.cooldown == -1:
        if not miss:
            ability.recharge = -1
        return
    var special = Constants.special_cooldowns.get(ability.type, false)
    if not special:
        if not miss:
            do_recharge(ability.cooldown)
    else:
        if miss:
            do_recharge(special[1])
        else:
            do_recharge(special[0])


func start_recharge(pvp: bool, miss: bool):
    if pvp:
        do_special_recharge(miss)
    elif not miss:
        do_recharge(ability.cooldown)


func recharge():
    if not ability:
        return
    set_state()

func set_color(num: float):
    modulate.a = num
    %icon.modulate.a = num
    %shine.modulate.a = num
    %name.modulate.a = num

func set_state():
    if ability.recharge == 0:
        disabled = false
        mouse_filter = Control.MOUSE_FILTER_STOP
        mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        recharge_label.visible = false
        set_color(1.0)
    else:
        disabled = true
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
        recharge_label.visible = ability.recharge >= 1 or ability.recharge == -1
        if ability.recharge == -1:
            recharge_text.add_theme_font_size_override("font_size", 10)
            recharge_text.text = tr("GBATTLE_ABILITY_DEPLETED")
        elif ability.recharge > 1:
            recharge_text.add_theme_font_size_override("font_size", 10)
            recharge_text.text = (tr("GBATTLE_ABILITY_RECHARGING") + " (%d)" % (ability.recharge - 1))
        elif ability.recharge == 1:
            recharge_text.add_theme_font_size_override("font_size", 8)
            recharge_text.text = tr("GBATTLE_ABILITY_READY_NEXT_ROUND")
        set_color(0.7)

    set_max_uses()

func _on_button_down() -> void :
    %icon.position.y += 1
    %name.position.y += 1
    %shine.position.y += 1


func _on_button_up() -> void :
    %icon.position.y -= 1
    %name.position.y -= 1
    %shine.position.y -= 1


func _on_maxusebg_mouse_entered() -> void :
    UiManager.spawn_tooltip("%d %s left" % [ability.max_uses, "uses" if ability.max_uses > 1 else "use"])

func _on_maxusebg_mouse_exited() -> void :
    UiManager.delete_tooltip()
