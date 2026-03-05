class_name Relic

var id: int
var name: String
var desc: String
var effect: Dictionary
var cost: int
var cost_gems: int
var currency: String
var level: int
var special: Variant
var quantity: int = 0
var effects: String


func _init(dict: Dictionary, _quantity: int = 0) -> void :
    id = dict.get("id", 0)
    name = dict["name"]
    desc = dict.get("desc", "")
    effect = dict["effect"]
    cost = dict.get("cost", 0)
    currency = dict.get("currency", "").to_lower()
    level = dict.get("level", 0)
    special = dict.get("special", "")
    cost_gems = dict.get("cost_gems", 0)

    for stat in effect:
        if effect[stat] is bool:
            effects += "%s\n" % tr(Constants.stat_names[stat])
        else:
            effects += "%s %+d\n" % [tr(Constants.stat_names[stat]), effect[stat]]

    effects = effects.rstrip("\n")
    quantity = _quantity


func duplicate(_quantity: int) -> Relic:
    return Relic.new(
        {
            "id": id, 
            "name": name, 
            "desc": desc, 
            "effect": effect, 
            "cost": cost, 
            "currency": currency, 
            "level": level, 
            "special": special, 
            "cost_gems": cost_gems
        }, 
        _quantity
    )

func get_display_name():
    return ctr.get_relic_name(name)

func get_display_desc():
    var tr_key: String = "R_%d_D" % id
    var tr_text: String = tr(tr_key)
    if tr_key == tr_text:

        return desc + "."
    return tr_text + "."
