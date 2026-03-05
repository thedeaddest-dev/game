extends Control
class_name ShopPotion

@export var special: bool = false

var potion: Potion
var sell: bool = false


func setup(_potion: Potion, _sell: bool = false):
    sell = _sell
    potion = _potion
    %name.text = potion.get_display_name()
    %name.update()
    %desc.text = potion.get_display_desc()
    %desc.update()
    %level.texture = load("res://assets/scenes/common/level%s.png" % potion.level)

    %image.texture = null
    HttpService.load_potion( %image, "texture", potion.name)

    %normal.visible = false if potion.special else true
    %special.visible = true if potion.special else false
    %bg.visible = false if potion.special else true
    %specialbg.visible = true if potion.special else false

    %name.add_theme_color_override(
        "font_color", Color("#5E390E") if potion.special else Color("#414F62")
    )
    %desc.add_theme_color_override(
        "font_color", Color("#7D5A12") if potion.special else Color("#5C7A92")
    )

    %button1.setup(potion.currency, potion.cost, sell)
    %button1.pressed.connect(_on_purchase)


func _on_purchase():
    var buy_popup: ShopBuyAmount = load("res://scenes/shop/shop_buy_amount.tscn").instantiate()
    UiManager.add_node_to_ui(buy_popup)
    buy_popup.setup(potion, sell)
