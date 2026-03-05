extends TextureButton
class_name AbilityButton

@export var enchanted: bool = false
@export var end: bool = false

@onready var name_label: MultiLineLabel = %name

var end_bg = preload("res://assets/scenes/abilities/AbilityButtonEndBG.png")
var conn_bg = preload("res://assets/scenes/abilities/AbilityButtonConnectingBG.png")

var end_enc_bg = preload("res://assets/scenes/abilities/AbilityButtonEndBGOver.png")
var conn_enc_bg = preload("res://assets/scenes/abilities/AbilityButtonConnectingBGOver.png")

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
    Server.Player.enchanted.connect(_on_enchant)

    var tooltip_scene = preload("res://scenes/common_ui/abilities/ability_tooltip.tscn")
    tooltip = tooltip_scene.instantiate()
    tooltip.visible = false
    tooltip.top_level = true
    add_child(tooltip)


func _show_tooltip():
    SoundManager.play_once("ui/button_roll")
    modulate = Color(1.1, 1.1, 1.1)
    tooltip.visible = true
    var button_top_center = Vector2(global_position.x + (size.x / 2), global_position.y)
    var tooltip_position = button_top_center
    tooltip_position.y -= (tooltip.size.y + tooltip_offset.y)
    tooltip_position.x -= tooltip.size.x / 2
    tooltip.global_position = tooltip_position


func _hide_tooltip():
    modulate = Color(1, 1, 1)
    tooltip.visible = false


func setup(_ability: Ability, _miscrit: PlayerMiscrit):
    miscrit = _miscrit
    ability = _ability
    name_label.text = ability.get_display_name().to_upper()

    enchanted = _miscrit.enchants.has(ability.id)
    texture_hover = end_enc_bg if end else conn_enc_bg
    %enchanted.visible = enchanted
    %icon.enchant = enchanted
    %icon.setup(ability.get_icon())
    tooltip.setup(ability, enchanted)

    if enchanted:
        texture_normal = end_enc_bg if end else conn_enc_bg
        name_label.position = Vector2i(55, 5)
        %enchanted.position = Vector2i(55, 45)
        %enchanted.size = Vector2i(114 if end else 100, 12)

        name_label.add_theme_color_override("font_outline_color", Color("#7E5A19"))
    else:
        texture_normal = end_bg if end else conn_bg
        name_label.position = Vector2i(55, 10)
        name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        name_label.add_theme_color_override("font_outline_color", Color("#1D3347"))

    name_label.custom_minimum_size = Vector2i(114 if end else 100, 43)
    name_label.size = Vector2i(114 if end else 100, 43)
    name_label.max_width = 113 if end else 98
    name_label.max_height = 43
    name_label.update()

    while name_label.size.y > 43:
        name_label.max_height -= 1
        name_label.size.y = 43
        name_label.update()


    if not enchanted:
        var down_image = texture_hover.get_image()
        down_image.flip_y()
        down_texture = ImageTexture.create_from_image(down_image)
        texture_pressed = down_texture
    else:
        texture_pressed = null


func _on_click():
    Ui.finish_tutorial_step()
    if enchanted:
        return
    SoundManager.play_once("ui/button_click")
    tooltip.visible = false
    var enchant: EnchantPopup = load("res://scenes/popup/enchant.tscn").instantiate()
    UiManager.add_node_to_ui(enchant)
    enchant.setup(ability, miscrit)


func _on_enchant(abilityId: int):
    if not ability:
        return
    if ability.id == abilityId:
        setup(ability, miscrit)


func _on_button_down() -> void :
    %icon.position.y += 1
    %name.position.y += 1
    %enchanted.position.y += 1


func _on_button_up() -> void :
    %icon.position.y -= 1
    %name.position.y -= 1
    %enchanted.position.y -= 1
