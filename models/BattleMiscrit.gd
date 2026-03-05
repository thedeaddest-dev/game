extends PlayerMiscrit
class_name BattleMiscrit

var negated: bool = false
var paralyzed: bool = false
var handicap: bool = false
var captured: bool = false
var wild: bool = false
var attempts: int = 0
var name: String
var max_hp: int
var boss: bool = false
var rating: int

func _init(data: Dictionary, pvp: bool, _wild: bool = false, _battle_type: String = ""):
    id = data["id"]
    xp = data["xp"]
    mId = data["mId"]
    chp = data["chp"]
    name = data["name"]
    level = data["level"]
    stats = {"hp": data["hp"]}
    rating = data.get("rating", 0)
    attempts = data.get("attempts", 0)

    if data["mId"] != -1:
        metadata = Server.MiscritDict[int(data["mId"])]
    else:
        boss = true
        metadata = Miscrit.new(data, true)

    nick = ""
    var player_miscrit = Server.Player.miscrits.get(id, null)
    if player_miscrit:
        enchants.assign(player_miscrit["enchants"])
    relic_slots = 4 if level == 35 else floori(level / 10.0)

    for i in range(4):
        if data["relics"][i]:
            relics[i] = Relic.new(data["relics"][i])
        else:
            relics[i] = null

    wild = _wild

    if not boss:
        set_curr_abilities()
    else:
        set_boss_abilities(data)
    set_ability_cooldowns(pvp)

    if _battle_type == "Random":
        for ability in curr_abilities:
            enchants.push_back(ability.id)

func set_boss_abilities(data: Dictionary):
    for ability in data["abilities"]:
        curr_abilities.append(Ability.new(ability))


func set_curr_abilities():
    var count = 0
    for i in Constants.level_keys:
        if i > level:
            break
        count += 1

    var og_abilities = metadata.abilities.slice(0, count)

    for ability in og_abilities:
        curr_abilities.append(ability.clone())
    curr_abilities.reverse()


func get_name(_evo: Variant = null):

    return ctr.get_miscrit_name(name)


func get_evo():
    if wild:
        return 0
    return super.get_evo()


func set_ability_cooldowns(pvp: bool):
    for ability in curr_abilities:
        ability.cooldown = ability.og_cooldown
        if ability.og_cooldown == -1:
            continue

        if ability.og_cooldown > 0:
            ability.cooldown += 1
        elif pvp:
            ability.cooldown = 2


func update_hp(_hp: int):
    chp -= _hp
    chp = clamp(chp, 0, stats["hp"])


func get_ability_by_id(_id: int) -> Ability:
    var ability_id = curr_abilities.find_custom( func(ab): return ab.id == _id)
    var ability: Ability = curr_abilities[ability_id]
    return ability


func clear_status():
    negated = false
    paralyzed = false
    handicap = false


func weak_against(check: String):
    var elements = Utils.slash_element(metadata.element).split("/")
    for element in elements:
        if Constants.element_weakness[element] == check:
            return true
    return false

func get_ability_text(ability_id: int, crit: float, miss: bool):

    var enchanted: bool = enchants.has(ability_id)
    var ability: Ability = get_ability_by_id(ability_id)
    if ability.element != "Misc" and ability.element != "Physical" and not miss:
        if crit == 2.0:
            return tr("GACTION_BAR_ENCHANTED_ABILITY_DOES_EXTRA_ELEMENTAL_DAMAGE" if enchanted else "GACTION_BAR_ABILITY_DOES_EXTRA_ELEMENTAL_DAMAGE") % ctr.get_ability_name(ability.name)
        elif crit == 0.5:
            return tr("GACTION_BAR_ENCHANTED_ABILITY_DOES_REDUCED_ELEMENTAL_DAMAGE" if enchanted else "GACTION_BAR_ABILITY_DOES_REDUCED_ELEMENTAL_DAMAGE") % ctr.get_ability_name(ability.name)

    return tr("GACTION_BAR_MISCRIT_USES_ENCHANTED_ABILITY" if enchanted else "GACTION_BAR_MISCRIT_USES_ABILITY") % [get_name(), ctr.get_ability_name(ability.name)]

func get_rating_sum():
    return rating

func recharge_abilities():
    for ability in curr_abilities:
        if ability.recharge > 0:
            ability.recharge -= 1


func reset_abilities():
    for ability in curr_abilities:

        if ability.recharge > 0:
            ability.recharge = 0


func restore_cooldowns(cooldowns: Dictionary):
    for ability in curr_abilities:
        var cd = cooldowns.get("%d" % ability.id, 0)
        ability.recharge = cd

func restore_uses(uses: Dictionary):
    for ability in curr_abilities:
        var cd = uses.get("%d" % ability.id, 0)
        ability.max_uses = cd

func reset_after_battle():
    for ability in curr_abilities:
        ability.recharge = 0
        ability.cooldown = ability.og_cooldown
