class_name Miscrit

var id: int
var element: String
var names: Array[String]
var rarity: String
var hp: String
var spd: String
var ea: String
var pa: String
var pd: String
var ed: String
var dual: bool

var boss: bool = false
var abilityOrder: Array[int]
var abilities: Array[Ability]
var locations: Dictionary
var areas: Array[String]
var descriptions: Array[String]
var unlocked: bool = false
var seen_evos: Array[bool] = [false, false, false, false]
var captured_evos: Array[bool] = [false, false, false, false]


func _sort_abilities() -> void :
    var order_map = {}
    for i in abilityOrder.size():
        order_map[abilityOrder[i]] = i

    var sorted = abilities.duplicate()
    sorted.sort_custom( func(a, b): return order_map[a.id] < order_map[b.id])
    abilities = sorted


func _first_element() -> String:
    var regex = RegEx.new()
    regex.compile("([A-Z][a-z]+)([A-Z][a-z]+)")
    var result = regex.search(element)
    if result:
        return result.get_string(1)
    return element


func get_bg() -> Resource:
    var first_element = _first_element()
    return load("res://assets/scenes/train/backgrounds/%s.jpg" % first_element.to_lower())


func _init(data: Dictionary, _boss: bool = false) -> void :
    if _boss:
        init_boss(data)
        return

    id = int(data["id"])
    element = data["element"]
    names.assign(data["names"])
    rarity = data["rarity"]
    hp = data["hp"]
    spd = data["spd"]
    ea = data["ea"]
    pa = data["pa"]
    ed = data["ed"]
    pd = data["pd"]
    dual = Utils.slash_element(element).contains("/")
    locations = data["locations"]

    descriptions.assign(data["descriptions"])
    abilityOrder.assign(data["ability_order"])
    var _abilities: Array[Ability]
    for i in abilityOrder.size():
        _abilities.append(Ability.new(data["abilities"][i]))

    abilities.assign(_abilities)
    _sort_abilities()

    for i in abilities.size():
        abilities[i].level = Constants.level_keys[i]

func init_boss(data: Dictionary) -> void :
    boss = true
    id = -1
    element = data["element"]

    names.assign([data["name"]])
    descriptions.assign([])
    abilityOrder.assign([])
    abilities.assign([])

func update_seen(packed: int):
    for evo in range(4):
        var flag = int(packed / pow(10, evo)) % 10
        if flag > 0:
            seen_evos[evo] = true
            captured_evos[evo] = flag == 2
    unlocked = seen_evos[0]

func get_display_name(evo: int = 0):
    return ctr.get_miscrit_name(names[evo])

func get_display_desc(evo: int = 0):
    var tr_key: String = "M_%d_%s_D" % [id, evo]
    var tr_text: String = tr(tr_key)
    if (tr_key == tr_text) or (tr_text == "-"):
        return descriptions[evo] + "."
    return tr_text + "."
