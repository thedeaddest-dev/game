class_name Pack

var id: String
var type: String
var desc: String
var quantity: int
var name: String

func _init(data: Dictionary):
    id = data.type
    type = Utils.to_spaced_pascal(data.type)
    if data.get("name", null):
        name = data.name
    else:
        name = type
    desc = get_pack_desc()
    quantity = data.quantity

func get_pack_desc():
    match id:
        "common_pack":
            return "Contains 5 random Miscrits, mostly common"
        "silver_pack":
            return "Contains 5 rare and above Miscrits"
        "gold_pack":
            return "Contains 5 epic and above Miscrits"
        "bronze_pack":
            return "Contains 5 random Miscrits, mostly common"
        "relic_sack":
            return "Contains 3 random Relics"
