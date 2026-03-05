class_name Player_

var user_id: String
var username: String
var display_name: String
var gold: int
var gems: int
var event: int
var platinum: int
var virtue: int
var tutorial: bool
var level: int
var team: Array[int]
var last_heal: int
var next_wish_sk: Variant
var next_wish_vi: Variant

var next_xmas: Variant
var area: Area
var location: Location
var active_battle: String
var inventory_loaded: bool = false
var left_traits: Array[int]
var right_traits: Array[int]
var trait_reset: bool
var can_spin: bool
var has_image: bool
var daily_quest_progress: int
var teams: Array
var steam: Variant
var email: Variant
var apple: Variant
var google: Variant

var texture
var avatar: Dictionary
var relics: Array[Relic]
var potions: Array[Potion]
var packs: Array[Pack]
var items: Array[Item]
var miscrits: Dictionary[int, PlayerMiscrit]
var platinum_arena: Dictionary
var battle_arena: Dictionary
var daily_arena: Dictionary
var random_arena: Dictionary
var tickets: Dictionary
var boss_achievements: Dictionary
var campaign_info: Variant

signal changed(property: String, value: Variant)
signal enchanted(abilityId: int)
signal release_event
signal rename_event
signal rebonus_event(bonuses: Dictionary)
signal confirm_rebonus
signal inventory_updated
signal avatar_updated
signal finished_battle
signal trait_unlocked
signal achievements_loaded
signal on_teleport
signal quest_progressed
signal collection_claimed(id: int)

func _init(data: Dictionary) -> void :
    user_id = data["user_id"]
    username = data["username"]
    has_image = data["has_image"]
    gold = data["gold"]
    gems = data["gems"]
    platinum = data["platinum"]
    event = data.get("event", 0)
    level = data["level"]
    tutorial = data["tutorial"]
    steam = data.get("steam", null)
    email = data.get("email", null)
    apple = data.get("apple", null)
    google = data.get("google", null)

    daily_quest_progress = data.get("daily_quest_progress", 0)

    team.assign(data["team_order"])
    can_spin = data["last_spin"]
    trait_reset = data["trait_reset"]
    display_name = data["display_name"]
    left_traits.assign(data["left_traits"])
    right_traits.assign(data["right_traits"])
    boss_achievements.assign(data["boss_achievements"])
    tickets.assign(data["tickets"])

    location = Location.new(data["area"]["location"])
    area = Area.new(data["area"])

    avatar = JSON.parse_string(data["avatar"])
    avatar["skin"] = Color(avatar["skin"])

    virtue = data["virtue"]
    last_heal = int(Time.get_unix_time_from_system())

    var timestamp = Time.get_unix_time_from_datetime_string(data["last_wish_SK"])
    next_wish_sk = timestamp - timestamp % 86400 + 86400

    timestamp = Time.get_unix_time_from_datetime_string(data["last_wish_VI"])
    next_wish_vi = timestamp - timestamp % 86400 + 86400

    timestamp = Time.get_unix_time_from_datetime_string(data["last_xmas"])
    next_xmas = timestamp - timestamp % 86400 + 86400

    active_battle = data.get("battle", "")

    for miscrit in data.miscrits:
        miscrits[int(miscrit["id"])] = PlayerMiscrit.new(miscrit)

    achievements_loaded.emit()
    Settings.add_account({"email": email, "steam": steam, "username": username, "user_id": user_id, "level": level})
    LocalData.load_user_local_data(username)


func set_prop(property: StringName, value: Variant) -> bool:
    if property in self:
        self[property] = value
        changed.emit(property, value)
        return true
    return false

func get_display_name():
    return display_name.split(" ")[0]

func load_inventory():
    if inventory_loaded:
        return
    var res = await Server.rpc_call("get_inventory")
    if not res["success"]:
        await Main.fatal_error("get_inventory")
    else:
        var inventory = res["data"]
        var curr_relics = inventory["relics"].map( func(relic): return Relic.new(relic["relic"], relic["quantity"]))
        var curr_potions = inventory["potions"].map( func(potion): return Potion.new(potion["potion"], potion["quantity"]))
        split_inventory_objects(inventory["inventory"])
        relics.assign(curr_relics.filter( func(relic: Relic): return relic.quantity != 0))
        potions.assign(curr_potions.filter( func(potion: Potion): return potion.quantity != 0))
        sort_inventory("relics")
        sort_inventory("potions")
        inventory_loaded = true

func split_inventory_objects(inventory: Array):
    for item in inventory:
        if "_pack" in item.type or "_sack" in item.type:
            packs.push_back(Pack.new(item))
        else:
            items.push_back(Item.new(item, item.quantity))
    packs = packs.filter( func(pack: Pack): return pack.quantity != 0)
    items = items.filter( func(item: Item): return item.quantity != 0)


func update_inventory(type: String, new_item: Variant, count: int):
    if !inventory_loaded:
        return
    var curr: Array = get(type)
    var idx = curr.find_custom( func(item): return item.id == new_item.id)
    if idx != -1:
        curr[idx].quantity += count
    else:
        var dup = new_item.duplicate(count)
        curr.append(dup)
    if count < 0:
        curr = curr.filter( func(item): return item.quantity > 0)
        set(type, curr)
        inventory_updated.emit()
    if type != "items":
        sort_inventory(type)

func update_packs(id: String, count: int):
    if !inventory_loaded:
        return
    var curr: Array[Pack] = packs
    var idx = curr.find_custom( func(pack: Pack): return pack.id == id)
    if idx != -1:
        curr[idx].quantity += count
    else:
        var pack = Pack.new({"type": id, "quantity": count})
        curr.append(pack)
    if count < 0:
        curr = curr.filter( func(item: Pack): return item.quantity > 0)
    packs = curr
    inventory_updated.emit()

func get_arena(type: String):
    var res = await Server.rpc_call("get_%s_arena" % type, {}, true)
    var data = res.get("data", {})
    set_team_hp(data.get("team", []))
    set("%s_arena" % type, data.get("info", {}))
    return res["success"]

func set_location(data: Dictionary):
    area = Area.new(data)
    location = Location.new(data["location"])


func enchant_ability(miscritId: int, abilityId: int):
    miscrits[miscritId].enchants.append(abilityId)
    enchanted.emit(abilityId)


func rename(miscritId: int, nickname: String):
    miscrits[miscritId].nick = nickname
    rename_event.emit()


func release(miscritId: int):
    miscrits.erase(miscritId)
    team.erase(miscritId)
    release_event.emit()


func release_multiple(miscritIds: Array):
    for id in miscritIds:
        miscrits.erase(id)
        team.erase(id)
    release_event.emit()


func retrain(miscritId: int):
    var miscrit: PlayerMiscrit = miscrits[miscritId]
    miscrit.retrain()
    rename_event.emit()


func rebonus(miscritId: int, bonuses: Dictionary):
    var miscrit: PlayerMiscrit = miscrits[miscritId]
    miscrit.rebonus(bonuses)
    rebonus_event.emit(bonuses)


func swap_bonus(miscritId: int, stat1: String, stat2: String):
    var miscrit: PlayerMiscrit = miscrits[miscritId]
    miscrit.swap_bonus(stat1, stat2)
    rename_event.emit()

func update_stat(miscritId: int, stat: String, color: int):
    var miscrit: PlayerMiscrit = miscrits[miscritId]
    miscrit.update_stat(stat, color)
    rename_event.emit()

func insert_miscrit(data: Dictionary):

    data["nick"] = ""
    data["exp"] = 0
    data["level"] = 1
    for stat in Constants.stat_keys:
        data["%s_bonus" % stat] = 0
    data["bonus_level"] = 1
    data["temp_bonus"] = {}
    data["relics"] = []
    data["enchants"] = []
    data["chp"] = 969

    var miscrit = PlayerMiscrit.new(data, Server.MiscritDict[int(data["mId"])])
    miscrits[int(data["id"])] = miscrit
    miscrit.mark_seen(true)
    miscrit.mark_captured()
    return miscrit


func insert_captured_miscrit(miscrit: Dictionary):

    var data = {}

    data["id"] = int(miscrit.id)
    data["mId"] = int(miscrit.mId)
    data["nick"] = miscrit.nick
    data["exp"] = 0
    data["level"] = 1
    data["chp"] = 969

    for stat in Constants.stat_keys:
        data[stat] = miscrit.stars[stat]
        data["%s_bonus" % stat] = 0

    data["bonus_level"] = 1
    data["temp_bonus"] = {}
    data["relics"] = []
    data["enchants"] = []

    var player_miscrit = PlayerMiscrit.new(data, Server.MiscritDict[int(data["mId"])])
    miscrits[int(data["id"])] = player_miscrit
    player_miscrit.mark_seen(true)
    player_miscrit.mark_captured()
    add_captured_team(player_miscrit)
    return player_miscrit

func get_fake_miscrit(mid: int, stars: Dictionary):
    var data = {}
    data["id"] = -69
    data["mId"] = mid
    data["nick"] = ""
    data["exp"] = 0
    data["level"] = 1
    data["chp"] = 969

    for stat in Constants.stat_keys:
        data[stat] = stars[stat]
        data["%s_bonus" % stat] = 0

    data["bonus_level"] = 1
    data["temp_bonus"] = {}
    data["relics"] = []
    data["enchants"] = []

    var player_miscrit = PlayerMiscrit.new(data, Server.MiscritDict[mid])
    return player_miscrit


func add_captured_team(miscrit: PlayerMiscrit):
    if team.size() < 4:
        team.append(miscrit.id)


func sort_miscrits() -> Dictionary[int, PlayerMiscrit]:
    var sorted_keys = miscrits.keys()
    sorted_keys.sort_custom( func(a, b):
        var a_level = miscrits[a].level
        var b_level = miscrits[b].level
        var a_rating = miscrits[a].get_rating_sum()
        var b_rating = miscrits[b].get_rating_sum()

        if a_level != b_level:
            return a_level > b_level

        if a_rating != b_rating:
            return a_rating > b_rating

        return miscrits[a].mId > miscrits[b].mId
    )

    var temp_dict = miscrits.duplicate()
    miscrits.clear()
    for key in sorted_keys:
        miscrits[key] = temp_dict[key]
    return miscrits


func filter_miscrits(_level: int) -> Array[int]:
    var sorted_keys = miscrits.keys()
    var level_miscrits = sorted_keys.filter( func(key): return miscrits[key].level == _level)
    return level_miscrits

func filter_collection_miscrits(ids: Array) -> Array[int]:
    var sorted_keys = miscrits.keys()
    var valid = sorted_keys.filter( func(key): return ids.has(miscrits[key].mId))
    var level_miscrits = valid.filter( func(key): return miscrits[key].level == 1)
    var non_team = level_miscrits.filter( func(key): return !team.has(miscrits[key].id))
    return non_team

func sort_inventory(type: String):
    var curr = get(type)
    curr.sort_custom( func(a, b): return a["cost"] < b["cost"])


func update_avatar(config: Dictionary):
    for key in config.keys():
        avatar[key] = config[key]
    avatar_updated.emit()


func heal_team(instant = false):
    for miscrit in miscrits.values():
        miscrit.chp = 969
    set_prop("team", team)
    if not instant:
        set_prop("virtue", virtue - 10)
        last_heal = int(Time.get_unix_time_from_system())
    else:
        set_prop("platinum", platinum - 5)


func all_miscrits_dead() -> bool:
    var count = 0
    for _id in team:
        if miscrits[_id].chp == 0:
            count += 1
    return count == team.size()


func all_miscrits_unique() -> bool:
    var team_ids = []
    for _id in team:
        if team_ids.has(miscrits[_id].mId):
            return false
        else:
            team_ids.append(miscrits[_id].mId)
    return true


func all_miscrits_maxed() -> bool:
    for _id in team:
        if miscrits[_id].level != 35:
            return false
    return true


func all_miscrits_healthy() -> bool:
    for miscrit in miscrits.values():
        if miscrit.chp < miscrit.stats["hp"]:
            return false
    return true


func remove_miscrits(ids: Array[int]):
    for _id in ids:
        miscrits.erase(_id)


func is_team_injured():
    for id in team:
        if miscrits[id].chp < miscrits[id].stats.hp:
            return true
    return false


func get_team_rating():
    var rating = 0
    for id in team:
        rating += miscrits[id].get_rating_points()
    return rating


func unlock_trait(_level: int, side: String):
    if side == "LEFT":
        left_traits.append(_level)
    else:
        right_traits.append(_level)
    trait_unlocked.emit()


func reset_traits():
    trait_reset = false
    left_traits.assign([])
    right_traits.assign([])
    trait_unlocked.emit()

func boss_defeated(key: String):
    boss_achievements[key] = true
    achievements_loaded.emit()

func load_campaign_info(force: bool = false):
    if campaign_info and campaign_info["curr_day"] != Utils.get_utc_day():
        campaign_info = null
    if !force and campaign_info:
        return campaign_info
    var res = await Server.rpc_call("get_campaign", {}, true)
    if not res["success"]:
        campaign_info = null
        return null
    else:
        campaign_info = res["data"]
        campaign_info["curr_day"] = Utils.get_utc_day()
        return campaign_info

func update_saved_teams():
    for _team in teams:
        var crits = _team["miscrits"]
        for crit in crits:
            if not miscrits.has(int(crit)):
                crits.erase(crit)

func load_teams():
    if teams:
        return teams
    var res = await Server.rpc_call("get_player_teams")
    if not res["success"]:
        Main.show_popup(tr("GERRORS_LOADING_TEAM"))
        return false
    else:
        teams = res["data"]["teams"]
        if teams.size() == 0:
            teams = Settings.get_player_teams()
            return true
        return true

func update_balance():
    var res = await Server.rpc_call("get_balance", {}, true)
    if not res["success"]:
        Main.fatal_error("update_balance", 0, "Failed to update balance")
    else:
        var data = res["data"]
        Server.Player.set_prop("platinum", data.platinum)
        Server.Player.set_prop("gems", data.gems)
        Server.Player.set_prop("gold", data.gold)

func get_token(type: String):
    var item = items.find_custom( func(_item: Item): return _item.id == type)
    if item != -1:
        return items[item]
    else:
        return {"quantity": 0}

func set_team_hp(live_team: Array):
    for curr in live_team:
        var miscrit = miscrits[int(curr.id)]
        miscrit.chp = curr.chp

    Server.Player.set_prop("team", team)
