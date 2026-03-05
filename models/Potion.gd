class_name Potion

var id: int
var name: String
var desc: Variant
var type: String
var effect: Dictionary
var cost: int
var currency: String
var level: int
var special: Variant
var quantity: int = 0
var sellable: bool
var used: bool = false

func _init(dict: Dictionary, _quantity: int = 0) -> void :
    id = dict["id"]
    name = dict["name"]
    desc = dict.get("desc", "")
    type = dict["type"]
    effect = dict["effect"]
    cost = dict.get("cost", 0)
    currency = dict.get("currency", "gold").to_lower()
    level = dict["level"]
    special = dict.get("special", "")
    sellable = dict.get("sellable", false)
    quantity = _quantity



func duplicate(_quantity: int) -> Potion:
    return Potion.new(
        {
            "id": id, 
            "name": name, 
            "desc": desc, 
            "type": type, 
            "effect": effect, 
            "cost": cost, 
            "currency": currency, 
            "level": level, 
            "special": special, 
            "sellable": sellable
        }, 
        _quantity
    )

func get_display_name():
    return ctr.get_potion_name(name)

func get_display_desc():
    var tr_key: String = "P_%d_D" % id
    var tr_text: String = tr(tr_key)
    if tr_key == tr_text:

        return desc
    return tr_text
