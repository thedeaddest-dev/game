extends TextureRect
class_name BattleBackground

const bgs: = {
    "forest": 4, 
    "mountain": 7, 
    "sunfall_shores": 5, 
    "mansion": 2, 
    "cave": 2, 
    "hidden_forest": 1, 
    "moon": 3
}

func get_random_bg():
    var location = bgs.keys().pick_random()
    var area = randi_range(1, bgs[location])
    return "%s%s" % [location, area]

func load_background(type: String, opponent: BattlePlayer) -> void :
    var bg = type
    var location = Server.Player.location.name
    var area = Server.Player.area.id
    match type:
        "GlobalBoss":
            bg = "monks_mountain3"
        "Wild", "Boss":
            var opponent_name = opponent.current_name()
            if opponent_name.ends_with("_elementum") or opponent_name == "singularitas":
                var battle_node = get_parent().get_parent().get_parent()

                battle_node.battle_miscrits.get_node("%foe_position").position += Vector2(0, -35)
                battle_node.battle_miscrits.get_node("%player_position").position += Vector2(8, -29)
                self.position.y -= 35

                bg = "boss/%s" % location
            elif opponent_name == "ylil_nosaj":
                bg = "shack"
                self.flip_h = true
            else:
                match location:
                    "mount_gemma":
                        var background_id = (
                            WorldManager.location_node.get_node("background_areas_parent").current_id
                        )
                        if background_id == 2:
                            if Server.Player.boss_achievements.get("earth_elementum", false):
                                bg = "mountain2"
                            else:
                                bg = "mountain7"
                        else:
                            bg = "mountain%d" % [background_id]
                    "mansion":
                        bg = "mansion1" if area == 1 else "mansion2"

                    "sunfall_shores" when area == 4:
                        if Server.Player.boss_achievements.get("wind_elementum", false):
                            bg = "sunfall_shores4"
                        else:
                            bg = "sunfall_shores5"
                    "miscrian_jungle" when area == 4:
                        if Server.Player.boss_achievements.get("water_elementum", false):
                            bg = "miscrian_jungle5"
                        else:
                            bg = "miscrian_jungle4"
                    "miscrian_jungle" when type == "Boss":
                        bg = "%s%d" % [location, area + 1]
                    "cave":
                        bg = "cave1" if area != 4 else "cave2"
                    "hidden_forest":
                        bg = "hidden_forest1"
                    "moon" when area == 1:
                        var background_id = (
                            WorldManager.location_node.get_node("background_areas_parent").current_id
                        )
                        if background_id == 2:
                            bg = "moon3"
                        else:
                            bg = "moon1"
                    "shack":
                        bg = "shack" if area in [1, 2] else "shack_basement"
                    _:
                        bg = "%s%d" % [location, area]
        "Platinum", "Default", "Random":
            if location == "village":
                bg = "arena"
            else:
                bg = "vi_arena"
        "Duel":
            bg = "vi_arena" if Utils.get_previous_home() == "vi_town" else "arena"
        "Campaign":
            var level = opponent.level
            bg = Utils.get_campaign_property(level, "background")
        "Daily":
            bg = get_random_bg()
    self.position.y += {"mountain4": 40}.get(bg, 0)
    var place = load("res://assets/backgrounds/%s.jpg" % bg.to_lower())
    self.texture = place
