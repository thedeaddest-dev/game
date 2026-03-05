extends Control
class_name TrainTooltip

var BENEFITS: Array = [
    {"id": "level", "label": "UTRAIN_BENEFITS_LEVEL", "icon": "BenefitIconUpBlue"}, 
    {"id": "rank", "label": "UTRAIN_BENEFITS_RANK", "icon": "BenefitIconUpGreen"}, 
    {"id": "platinum", "label": "UTRAIN_BENEFITS_PLATINUM", "icon": "BenefitIconPlatinum"}, 
    {"id": "heal", "label": "UTRAIN_BENEFITS_HEAL", "icon": "BenefitIconHeal"}, 
    {"id": "ability", "label": "UTRAIN_BENEFITS_ABILITY", "icon": "BenefitIconEMark"}, 
    {"id": "evolve", "label": "UTRAIN_BENEFITS_EVOLVE", "icon": "BenefitIconQMark"}, 
    {"id": "stats", "label": "UTRAIN_BENEFITS_STATS", "icon": "BenefitIconUpBlue"}, 
    {"id": "talent", "label": "UTRAIN_BENEFITS_TRAIT", "icon": "BenefitIconUpGreen"}, 
    {"id": "arena", "label": "UTRAIN_BENEFITS_ARENA", "icon": "BenefitIconPlatinum"}
];

func count_new_abilities(miscrit: PlayerMiscrit, to_level: int):
    var count = 0
    for ability in miscrit.metadata.abilities:
        if ability.level > miscrit.level and ability.level <= to_level:
            count += 1
    return count

func setup(type: String, miscrit: PlayerMiscrit, middle: bool = false):
    for child in %benefits.get_children():
        child.free()
    %header.text = tr("UTRAIN_BENEFITS_TRAIN_TEXT" if type == "Train" else "UTRAIN_BENEFITS_EVOLVE_TEXT")
    if not middle:
        %arrow.position.x = 88 if type == "Train" else 68
    var evo = miscrit.get_evo()
    var metadata = miscrit.metadata
    for benefit in BENEFITS:
        match benefit.id:
            "level":
                if type == "Evolve" and miscrit.get_levels_to_evo() > 1:
                    benefit.label = tr("UTRAIN_BENEFITS_LEVELS") % miscrit.get_levels_to_evo()
                else:
                    benefit.label = tr("UTRAIN_BENEFITS_LEVEL")
            "rank":
                if miscrit.level >= 30:
                    continue
                if type == "Train" and miscrit.level % 10 != 9:
                    continue
                if metadata.captured_evos[evo + 1]:
                    continue
            "platinum":
                if miscrit.level >= 30:
                    continue
                if type == "Train" and miscrit.level % 10 != 9:
                    continue
                if metadata.captured_evos[evo + 1]:
                    continue
            "heal":
                if miscrit.chp >= miscrit.stats.hp:
                    continue
            "ability":
                var count = 0
                if type == "Train":
                    count = count_new_abilities(miscrit, miscrit.level + 1)
                else:
                    count = count_new_abilities(miscrit, miscrit.level + miscrit.get_levels_to_evo())
                if count == 0:
                    continue
                elif count > 1:
                    benefit.label = tr("UTRAIN_BENEFITS_ABILITIES") % count
                else:
                    benefit.label = tr("UTRAIN_BENEFITS_ABILITY")
            "evolve":
                if type != "Evolve":
                    if miscrit.level % 10 != 9:
                        continue
            "stats":
                pass
            "talent":
                if miscrit.level >= 30:
                    continue
                if metadata.captured_evos[evo + 1]:
                    continue
                if type == "Train" and miscrit.level % 10 != 9:
                    continue
                var next_level = Server.Player.level + 1
                if next_level not in Constants.traits.keys():
                    continue
            "arena":
                if miscrit.level != 34:
                        continue

        var benefit_label: TrainBenefit = load("res://scenes/train/train_benefit.tscn").instantiate()
        %benefits.add_child(benefit_label)
        benefit_label.setup(benefit)
        %bg.custom_minimum_size.y = 38 + (26 * %benefits.get_child_count())
        %contentbg.custom_minimum_size.y = 26 + (26 * %benefits.get_child_count())
