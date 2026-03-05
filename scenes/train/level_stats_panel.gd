extends NinePatchRect
class_name LevelStatsPanel

@onready var stats_container: GridContainer = $bg / stats

var has_bonuses: = false
var keys = ["hp", "pa", "spd", "ed", "ea", "pd"]
var pending_bonuses: Dictionary
var skipped: bool

func setup(stats: Dictionary, bonuses: Dictionary, levels: int):
    for i in keys.size():
        var level_stat: LevelUpStat = stats_container.get_child(i)
        level_stat.setup(stats[keys[i]] - bonuses[keys[i]], bonuses[keys[i]], levels)

func setup_rebonus(miscrit: PlayerMiscrit, bonuses: Dictionary):
    for i in keys.size():
        var level_stat: LevelUpStat = stats_container.get_child(i)
        var key = "%s_bonus" % keys[i]
        level_stat.rebonus = true
        level_stat.setup(miscrit[key], bonuses[key], 10)

func animate_bonus(bonuses: Dictionary):
    skipped = false
    pending_bonuses = bonuses.duplicate()
    has_bonuses = true
    for stat in bonuses.keys():
        if not bonuses[stat]:
            continue
        if skipped:
            return
        var node = get_node("%" + stat)
        node.toggle_bonus(bonuses[stat])
        await get_tree().create_timer(1).timeout

func skip_to_final():
    skipped = true

    for stat in stats_container.get_children():
        if stat is LevelUpStat:
            stat.skip_to_final()


    var sum = 0
    for stat in pending_bonuses.keys():
        sum += pending_bonuses[stat]
    if sum <= 1:
        return


    if has_bonuses and pending_bonuses:
        for stat in pending_bonuses.keys():
            if not pending_bonuses[stat]:
                continue
            var node = get_node("%" + stat)
            if node:
                node.toggle_bonus(pending_bonuses[stat])
