extends Control
class_name PediashopPage

@onready var header_name: LabelAutoSizer = $Header / Name
@onready var element_icon: TextureRect = $Header / element_icon_large
@onready var rarity: Label = $Header / Rarity
@onready var miscrit_image: TextureRect = $ImageContainer / Image
@onready var hp: MiscripedaStat = $StatsPanel / Stats / hp_spd / hp
@onready var spd: MiscripedaStat = $StatsPanel / Stats / hp_spd / spd
@onready var ea: MiscripedaStat = $StatsPanel / Stats / ea_ed / ea
@onready var ed: MiscripedaStat = $StatsPanel / Stats / ea_ed / ed
@onready var pa: MiscripedaStat = $StatsPanel / Stats / pa_pd / pa
@onready var pd: MiscripedaStat = $StatsPanel / Stats / pa_pd / pd
@onready var abilities: GridContainer = $AbilitiesPanel / Abilities

@onready var right: TextureButton = $"../right"
@onready var left: TextureButton = $"../left"
@onready var price: Label = $purchase / price

var metadata: MiscritShop
var miscrit: Miscrit

func _ready():
    miscrit_image.draw.connect(_on_image_load)
    $purchase.pressed.connect(_on_purchase)
    $purchase.mouse_entered.connect(_on_mouse_entered)
    $purchase.mouse_exited.connect(_on_mouse_exited)

func setup(_miscrit: MiscritShop):
    metadata = _miscrit
    miscrit = metadata.miscrit

    price.text = "%s" % metadata.cost
    miscrit_image.texture = null
    element_icon.element = miscrit.element
    element_icon.update()

    header_name.set_text(miscrit.get_display_name(0))
    header_name._check_line_count()
    rarity.add_theme_color_override("font_color", Utils.get_rarity_color(miscrit.rarity))
    rarity.text = tr(Constants.rarity_to_display_text[miscrit.rarity])

    HttpService.load_miscrit(miscrit_image, "texture", miscrit, 0, "miscrits")

    hp.update("hp", miscrit.hp)
    ea.update("ea", miscrit.ea)
    ed.update("ed", miscrit.ed)
    pa.update("pa", miscrit.pa)
    pd.update("pd", miscrit.pd)
    spd.update("spd", miscrit.spd)

    update_abilities()
    visible = true


func _on_image_load():
    if not miscrit_image.texture:
        return
    var _size = miscrit_image.texture.get_size()
    if _size.x > 284 or _size.y > 216:
        miscrit_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH
        miscrit_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        miscrit_image.size_flags_vertical = Control.SIZE_EXPAND_FILL
    else:
        miscrit_image.expand_mode = TextureRect.EXPAND_KEEP_SIZE
        miscrit_image.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
        miscrit_image.size_flags_vertical = Control.SIZE_SHRINK_END


func update_abilities():
    var ability: MiscripediaAbility
    for i in range(12):
        ability = abilities.get_child(i)
        var miscrit_ability = miscrit.abilities[i]
        ability.setup(miscrit_ability, false)

func _on_purchase():
    var confirm: ShopBuyMiscrit = load("res://scenes/shop/shop_buy_miscrit.tscn").instantiate()
    UiManager.add_node_to_ui(confirm)
    confirm.setup(metadata)


func _on_mouse_entered():
    $purchase.modulate = Color(1.2, 1.2, 1.2)

func _on_mouse_exited():
    $purchase.modulate = Color(1.0, 1.0, 1.0)
