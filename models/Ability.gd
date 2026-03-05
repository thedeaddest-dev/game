class_name Ability

var id: int
var name: String
var level: int
var ap: int
var accuracy: int
var enchant: Dictionary
var element: String
var type: String
var target: String
var desc: String
var enchant_desc: String
var turns: int
var times: int
var additional: Array
var keys: Array
var cooldown: int
var og_cooldown: int
var immunity: int
var true_damage: bool
var variant: String
var recharge: int
var max_uses: int

func _init(data: Dictionary):
    id = data["id"]
    name = data["name"]
    ap = data.get("ap", 0)
    accuracy = data.get("accuracy", 100)
    enchant = data.get("enchant", {})
    element = data["element"]
    type = data["type"]
    target = data.get("target", "Foe")
    desc = data.get("desc", "")
    enchant_desc = data.get("enchant_desc", "")
    turns = data.get("turns", 0)
    times = data.get("times", 1)
    additional = data.get("additional", [])
    keys = data.get("keys", [])
    cooldown = data.get("cooldown", 0)
    immunity = data.get("immunity", 0)
    true_damage = data.get("true_dmg", false)
    variant = data.get("variant", "")
    max_uses = data.get("max_uses", 0)
    recharge = 0

    og_cooldown = cooldown

func clone():
    return Ability.new({
        "id": id, 
        "name": name, 
        "ap": ap, 
        "accuracy": accuracy, 
        "enchant": enchant, 
        "element": element, 
        "type": type, 
        "target": target, 
        "desc": desc, 
        "enchant_desc": enchant_desc, 
        "turns": turns, 
        "times": times, 
        "additional": additional, 
        "keys": keys, 
        "cooldown": cooldown, 
        "immunity": immunity, 
        "true_dmg": true_damage, 
        "variant": variant, 
        "max_uses": max_uses
    })

func get_additional_element():
    for addi in additional:
        if addi.get("element", "Misc") == "Misc":
            continue
        return addi["element"]
    return null


func get_icon() -> String:
    if type == "Dot" and element != "Misc":
        return "%s_poison" % element
    elif type == "Hot":
        return "heal"
    elif type == "ForceSwitch":
        return "confuse"
    elif true_damage:
        return "truedamage"
    elif element == "Misc":
        if type == "Buff":
            if ap > 0 and "acc" in keys:
                return "accuracy_buff"
            elif ap < 0 and "acc" in keys:
                return "accuracy_debuff"
            elif ap > 0:
                return "buff"
            elif ap < 0:
                return "debuff"
        elif type == "Bot":
            if ap > 0:
                return "bot_buff"
            else:
                return "bot_debuff"
        elif type == "Heal":
            return "heal"
    elif type == "Attack":
        return get_elemental_icon()
    return type


func get_elemental_icon():
    if element == "Physical":
        return "Physical"
    var additional_element = get_additional_element()
    if additional_element:
        if element == "Physical":
            return "%s_physical" % additional_element
        elif additional_element == "Physical":
            return "%s_physical" % element
        else:
            var dual = "%s%s" % [element.to_lower(), additional_element.to_lower()]
            if Constants.dual_icons.has(dual):
                return dual
            dual = "%s%s" % [additional_element.to_lower(), element.to_lower()]
            if Constants.dual_icons.has(dual):
                return dual
    return element


func get_enchant_price():
    var price: int = clamp(level, 1, 30) * 100
    if type in ["Confuse", "Sleep", "Heal", "Stun", "Paralyze"]:
        price += 500
    if len(additional):
        price += 500
    if enchant.has("additional"):
        price += 1000
    return price

func do_recharge(_cooldown: int):
    if _cooldown:
        recharge = _cooldown


func do_special_recharge(miss: bool):

    if cooldown == -1:
        if not miss:
            recharge = -1
        return
    var special = Constants.special_cooldowns.get(type, false)
    if not special:
        if not miss:
            do_recharge(cooldown)
    else:
        if miss:
            do_recharge(special[1])
        else:
            do_recharge(special[0])


func start_recharge(pvp: bool, miss: bool):
    if pvp:
        do_special_recharge(miss)
    elif not miss:
        do_recharge(cooldown)


func get_display_name():
    return ctr.get_ability_name(name)

func get_display_desc():
    return ctr.get_ability_desc(name, desc)

func get_display_enchant_desc():
    return ctr.get_ability_enchant_desc(name, enchant_desc)
