class_name PlayerMiscrit

const star_map: Dictionary = {"Weak": 1, "Moderate": 2, "Strong": 3, "Max": 4, "Elite": 5}

var v: int = 1
var id: int
var mId: int
var nick: String
var xp: int
var level: int
var hp: int
var fav: bool
var chp: int
var spd: int
var ea: int
var pa: int
var ed: int
var pd: int
var hp_bonus: int
var spd_bonus: int
var ea_bonus: int
var pa_bonus: int
var ed_bonus: int
var pd_bonus: int
var bonus_level: int
var relic_slots: int
var relic_count: int
var stats: Dictionary
var stats_desc: Dictionary
var temp_bonus: Dictionary
var temp_rebonus: Variant
var relics: Dictionary[int, Relic]
var alt_relics: Dictionary[int, Relic]
var enchants: Array[int]
var curr_abilities: Array[Ability]
var metadata: Miscrit
var empty: bool


func _init(data: Dictionary, _metadata: Variant = null) -> void :
    if data.get("v", 1) == 2:
        v = 2
        id = int(data.get("id", 69))
        mId = int(data["m"])
        nick = data.get("n", "")
        xp = data.get("x", 1)
        level = data.get("l", 1)
        hp = data.get("h", 1)
        spd = data.get("s", 1)
        ea = data.get("e", 1)
        pa = data.get("p", 1)
        ed = data.get("d", 1)
        pd = data.get("pd", 1)
        chp = data.get("c", 1)
        fav = data.get("f", false)
        hp_bonus = data.get("hb", 1)
        spd_bonus = data.get("sb", 1)
        ea_bonus = data.get("eb", 1)
        pa_bonus = data.get("pb", 1)
        ed_bonus = data.get("db", 1)
        pd_bonus = data.get("pdb", 1)
        relic_slots = 4 if level == 35 else floori(level / 10.0)
        bonus_level = data.get("bl", 0)
        temp_bonus = data.get("temp_bonus", {})
        temp_rebonus = data.get("tr", null)
    else:
        id = int(data.get("id", 69))
        mId = int(data["mId"])
        nick = data.get("nick", "")
        xp = data.get("exp", 1)
        level = data.get("level", 1)
        hp = data.get("hp", 1)
        spd = data.get("spd", 1)
        ea = data.get("ea", 1)
        pa = data.get("pa", 1)
        ed = data.get("ed", 1)
        pd = data.get("pd", 1)
        chp = data.get("chp", 1)
        fav = data.get("fav", false)
        hp_bonus = data.get("hp_bonus", 1)
        spd_bonus = data.get("spd_bonus", 1)
        ea_bonus = data.get("ea_bonus", 1)
        pa_bonus = data.get("pa_bonus", 1)
        ed_bonus = data.get("ed_bonus", 1)
        pd_bonus = data.get("pd_bonus", 1)
        relic_slots = 4 if level == 35 else floori(level / 10.0)
        bonus_level = data.get("bonus_level", 0)
        temp_bonus = data.get("temp_bonus", {})
        temp_rebonus = data.get("temp_rebonus", null)

    if data.get("id", null) == null:
        empty = true

    if _metadata:
        metadata = _metadata
        set_metadata(true)

    if not empty:
        set_relics(data)
        if data.get("v", 1) == 2:
            enchants.assign(data.get("en", []))
        else:
            enchants.assign(data.get("enchants", []))

    if empty:
        set_metadata()


func set_metadata(skip: bool = false):
    if not skip:
        metadata = Server.MiscritDict[mId]
    if not empty:
        set_curr_abilities()
        set_stats()


func set_relics(data: Dictionary):
    for i in range(4):
        var key = "r" if v == 2 else "relic"
        var relic = data.get("%s%s" % [key, (i + 1)], null)
        var alt_relic = data.get("a%s%s" % [key, (i + 1)], null)

        if relic:
            relics[i] = Relic.new(relic)
        else:
            relics[i] = null

        if alt_relic:
            alt_relics[i] = Relic.new(alt_relic)
        else:
            alt_relics[i] = null


func set_curr_abilities():
    var count = 0
    for i in Constants.level_keys:
        if i > level:
            break
        count += 1

    curr_abilities.assign(metadata.abilities.slice(0, count))
    curr_abilities.reverse()


func get_evo() -> int:
    var evo = int(level / 10)
    return min(evo, 3)


func get_name(evo: Variant = null) -> String:
    if nick:
        return nick
    return metadata.get_display_name(evo if evo != null else get_evo())


func ready_to_train() -> bool:
    return xp >= Utils.get_exp_needed(level)


func ready_to_evolve() -> bool:
    var to_level = (get_evo() + 1) * 10 if level < 30 else 35
    return xp >= Utils.get_exp_needed(to_level - 1)


func get_levels_to_evo() -> int:
    var max_level = (get_evo() + 1) * 10 if level < 30 else 35
    return max_level - level


func update_xp(inc: int):
    xp += inc
    xp = min(xp, Utils.get_exp_needed(level))


func get_train_price(to_level: int) -> int:
    var price: int = 0
    if level >= 30:
        price = 25
    elif level >= 20:
        price = 18
    elif level >= 10:
        price = 10
    else:
        price = 4
    return (to_level - level) * price


func get_level_train_price() -> int:
    if ready_to_train():
        return 0
    return get_train_price(level + 1)


func get_evo_train_price() -> int:
    if ready_to_evolve():
        return 0
    var to_level = (get_evo() + 1) * 10 if level < 30 else 35
    return get_train_price(to_level)


func get_rebonus_price(_stats: Array) -> int:
    var sum = 0
    for stat in Constants.stat_keys:
        sum += get("%s_bonus" % stat)
    return ((34 * 3 + 34) - sum) + Constants.rebonus_prices[_stats.size()]


func update_stats(bonuses: Dictionary):
    var old_stats = stats.duplicate()
    for stat in Constants.stat_keys:
        var key = "%s_bonus" % stat
        set(key, bonuses.get(key))
    set_stats()
    var diff = {}
    for stat in Constants.stat_keys:
        diff[stat] = stats[stat] - old_stats[stat]
    return diff


func train_stats(bonuses: Dictionary, levels: int) -> Dictionary:
    xp = 0
    chp = 969
    bonus_level = level
    level += levels
    relic_slots = 4 if level == 35 else floori(level / 10.0)
    set_curr_abilities()
    return update_stats(bonuses)


func add_bonus(bonuses: Dictionary):
    bonus_level = level
    return update_stats(bonuses)

func swap_bonus(stat1: String, stat2: String):
    var tmp = get("%s_bonus" % stat2)
    set("%s_bonus" % stat2, get("%s_bonus" % stat1))
    set("%s_bonus" % stat1, tmp)
    set_stats()

func update_stat(stat: String, color: int):
    set(stat, color)
    set_stats()

func retrain():
    xp = 0
    chp = 969
    level = 1
    bonus_level = 1
    relic_slots = 0
    relics.assign({0: null, 1: null, 2: null, 3: null})
    enchants.assign([])
    set_curr_abilities()

    for key in Constants.stat_keys:
        set("%s_bonus" % key, 0)
    set_stats()


func rebonus(bonuses: Dictionary):
    bonus_level = 35
    temp_bonus = bonuses


func confirm_rebonus():
    for stat in Constants.stat_keys:
        var bonus = "%s_bonus" % stat
        set(bonus, temp_bonus[bonus])
    set_stats()
    Server.Player.confirm_rebonus.emit()


func set_stats():
    for stat in Constants.stat_keys:
        var value: int
        if stat == "hp":
            var global_value = 12 + star_map[metadata.get(stat)] * 2 + float(get(stat) * 1.5)
            global_value /= 5
            value = int((level * global_value) + 10)
        else:
            var global_value: float = 3 + star_map[metadata.get(stat)] * 2 + float(get(stat) * 1.5)
            global_value /= 6
            value = int((level * global_value) + 5)
        stats[stat] = value
        stats_desc[stat] = tr(Constants.stat_names[stat]) + "\n"
        var bonus = get("%s_bonus" % stat)
        if bonus:
            stats[stat] += bonus
            stats_desc[stat] += tr("GBONUS_D") % bonus

    add_relic_stats()


func add_relic_stats():
    var total = {}
    relic_count = 0
    for relic in relics.values():
        if not relic:
            continue
        relic_count += 1
        for key in relic.effect:
            if key not in Constants.stat_keys:
                continue
            stats[key] += int(relic.effect[key])
            if key in total:
                total[key] += int(relic.effect[key])
            else:
                total[key] = int(relic.effect[key])
    for stat in total:
        stats_desc[stat] += tr("GRELICS_D") % total[stat]


func equip_relic(slot: int, relic: Relic, alt: bool):
    if !alt:
        relics[slot] = relic
    else:
        alt_relics[slot] = relic
    set_stats()
    Server.Player.set_prop("team", Server.Player.team)

func switch_relic(slot: int):
    var relic = relics[slot]
    var alt_relic = alt_relics[slot]
    var temp = alt_relic
    alt_relics[slot] = relic
    relics[slot] = temp
    set_stats()
    Server.Player.set_prop("team", Server.Player.team)

func get_rating_sum():
    var sum = 0
    for stat in Constants.stat_keys:
        sum += get(stat)
    return sum

func get_rating():
    var sum = get_rating_sum()
    if sum == 0:
        return ""
    return Constants.ratings[18 - sum]


func mark_seen(unlocked: bool = false):
    if unlocked:
        metadata.unlocked = true
    metadata.seen_evos[get_evo()] = true


func mark_captured():
    metadata.captured_evos[get_evo()] = true


func get_rating_points():
    return Constants.rating_points[metadata.rarity]


func get_stat_by_color(stat: String, color: int):
    var value: int
    if stat == "hp":
        var global_value = 12 + star_map[metadata.get(stat)] * 2 + float(color * 1.5)
        global_value /= 5
        value = int((level * global_value) + 10)
    else:
        var global_value: float = 3 + star_map[metadata.get(stat)] * 2 + float(color * 1.5)
        global_value /= 6
        value = int((level * global_value) + 5)

    value += get("%s_bonus" % stat)
    for relic in relics.values():
        if not relic:
            continue
        if stat not in relic.effect:
            continue
        value += int(relic.effect[stat])

    return value
