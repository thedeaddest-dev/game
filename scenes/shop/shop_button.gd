extends TextureButton
class_name ShopBuyButton

@export var miscrit: bool = false
@export var type: String = "platinum"
@export var price: int = 69

var sell: bool = false

var types = {
    "gold": load("res://assets/scenes/shop/ShopButtonBuyGold.png"), 
    "gems": load("res://assets/scenes/shop/ShopButtonBuyMiscritGems.png"), 
    "platinum": load("res://assets/scenes/shop/ShopButtonBuyPlatinum.png"), 
}


func setup(_type: String, _price: int, _sell: bool = false):
    sell = _sell
    type = _type.to_lower()
    price = _price
    texture_normal = types[type]
    %amount.text = "%d" % (price / 2 if sell else price)
    if miscrit:
        %amount.text = "View"


func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip(tr("GCLICK_TO_SELL" if sell else "GCLICK_TO_BUY"))
    SoundManager.play_once("ui/button_roll")
    modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    modulate = Color(1, 1, 1)
