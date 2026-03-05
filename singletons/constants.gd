extends Node

func _ready() -> void :
    load_json()

const BOT_TIMEOUT: int = 91
const level_keys: Array[int] = [0, 1, 4, 7, 10, 13, 16, 19, 22, 25, 28, 30]
const stat_keys: Array[String] = ["hp", "spd", "ea", "ed", "pa", "pd"]
const ratings: Array[String] = ["S+", "S", "A+", "A", "B+", "B", "C+", "C", "D+", "D", "F+", "F", "F-"]
const rating_points: Dictionary[String, int] = {"Legendary": 5, "Exotic": 4, "Epic": 3, "Rare": 2, "Common": 1}
const rebonus_prices: Dictionary[int, int] = {0: 25, 1: 60, 2: 50, 3: 45, 4: 50, 5: 60};
const rating_colors: Dictionary = {
    "F": Color(0.484, 0.666, 0.586), 
    "E": Color(0.075, 0.71, 0.678), 
    "D": Color(0.733, 0.706, 0.274), 
    "C": Color(0.837, 0.35, 0.91), 
    "B": Color(0.179, 0.711, 0.161), 
    "A": Color(0.945, 0.2, 0.158), 
    "S": Color(0.831, 0.298, 0)
}
const element_weakness: Dictionary[String, String] = {
    "Fire": "Water", 
    "Water": "Nature", 
    "Nature": "Fire", 
    "Wind": "Lightning", 
    "Lightning": "Earth", 
    "Earth": "Wind", 
    "Physical": ""
}
const dual_icons: = [
    "fireearth", 
    "firelightning", 
    "firewind", 
    "natureearth", 
    "naturelightning", 
    "naturewind", 
    "waterearth", 
    "waterlightning", 
    "waterwind"
]
const stat_names: = {
    "hp": "CSNHP", 
    "spd": "CSNSPD", 
    "ea": "CSNEA", 
    "pa": "CSNPA", 
    "ed": "CSNED", 
    "pd": "CSNPD", 
    "SI": "CSNSI", 
    "CI": "CSNCI", 
    "acc": "CSNACC", 
}

const rarity_to_display_text: = {
    "Common": "CRCOMMON", 
    "Rare": "CRRARE", 
    "Epic": "CREPIC", 
    "Exotic": "CREXOTIC", 
    "Legendary": "CRLEGENDARY"
}

const miscrit_stat_to_display_text: = {
    "Weak": "MISCRIT_STAT_WEAK", 
    "Moderate": "MISCRIT_STAT_MODERATE", 
    "Strong": "MISCRIT_STAT_STRONG", 
    "Max": "MISCRIT_STAT_MAX", 
    "Elite": "MISCRIT_STAT_ELITE"
}

const element_to_display_text: = {
    "Water": "E", 
    "Nature": "E", 
    "Fire": "E", 
    "Wind": "E", 
    "Earth": "E", 
    "Lightning": "E", 
    "Physical": "E", 
}

const status_texts: = {
    "Sleep": "BATTLE_ACTION_EFFECT_SLEEP", 
    "Confuse": "BATTLE_ACTION_EFFECT_CONFUSE", 
    "Paralyze": "BATTLE_ACTION_EFFECT_PARALYZE", 
    "Antiheal": "BATTLE_ACTION_EFFECT_ANTIHEAL", 
    "Poison": "BATTLE_ACTION_EFFECT_POISON", 
    "Dot": "BATTLE_ACTION_EFFECT_DOT", 
    "Hot": "BATTLE_ACTION_EFFECT_HOT", 
    "CI": "BATTLE_ACTION_EFFECT_CI", 
    "SI": "BATTLE_ACTION_EFFECT_SI", 
    "PI": "BATTLE_ACTION_EFFECT_PI", 
    "AI": "BATTLE_ACTION_EFFECT_AI", 
    "Block": "BATTLE_ACTION_EFFECT_BLOCK", 
    "Barbed": "BATTLE_ACTION_EFFECT_BARBED", 
    "Bleed": "BATTLE_ACTION_EFFECT_BLEED", 
    "SwitchCurse": "BATTLE_ACTION_EFFECT_SWITCH_CURSE", 
    "Bot": "Buff Over Time", 
    "Ethereal": "Ethereal", 
    "Disease": "Disease"
}

const special_cooldowns: = {
    "Sleep": [5, 4], 
    "Confuse": [5, 4]
}

var hairs: = {
    "male":
    {
        "black":
        [
            "buzz_cut_black", 
            "fabio_black", 
            "faux_black", 
            "messy_short_black", 
            "spikey_sideburns_black", 
            "wavy_black"
        ], 
        "brown":
        [
            "buzz_cut_brown", 
            "fabio_brown", 
            "faux_brown", 
            "messy_short_brown", 
            "spiky_sideburns_brown", 
            "wavy_brown"
        ], 
        "blonde":
        [
            "buzz_cut_blonde", 
            "fabio_blonde", 
            "faux_blonde", 
            "messy_short_blonde", 
            "spiky_sideburns_blonde", 
            "wavy_blonde"
        ], 
        "red":
        [
            "buzz_cut_red", 
            "fabio_red", 
            "faux_red", 
            "messy_short_red", 
            "spiky_sideburns_red", 
            "wavy_red"
        ]
    }, 
    "female":
    {
        "black":
        [
            "boho_black", 
            "messy_curls_black", 
            "messy_pony_black", 
            "short_black", 
            "tiara_black", 
            "topknot_black"
        ], 
        "brown":
        [
            "boho_brown", 
            "messy_curls_brown", 
            "messy_pony_brown", 
            "short_brown", 
            "tiara_brown", 
            "topknot_brown"
        ], 
        "blonde":
        [
            "boho_blonde", 
            "messy_curls_blonde", 
            "messy_pony_blonde", 
            "short_blonde", 
            "tiara_blonde", 
            "topknot_blonde"
        ], 
        "red":
        ["boho_red", "messy_curls_red", "messy_pony_red", "short_red", "tiara_red", "topknot_red"]
    }
}

var outfits: = {
    "male":
    [
        "basic_stitch_yellow", 
        "black_strap_jacket", 
        "forester-blue", 
        "forester", 
        "green_tunic", 
        "hardcore_banana", 
        "hardcore_black_outfit", 
        "hardcore_clay", 
        "hardcore_moss", 
        "hardcore_steel", 
        "heavy_blue_grey_leather", 
        "heavy_leather_cool_blue", 
        "heavy_leather_deep_teal", 
        "heavy_leather_eggshell", 
        "heavy_leather_leaf_green", 
        "heavy_leather_orange_yellow", 
        "heavy_leather_red", 
        "heavy_leather_wrangler", 
        "leather_armor", 
        "leather_chaps_bronze", 
        "leather_chaps_coal", 
        "leather_chaps_cobalt", 
        "leather_chaps_copper", 
        "leather_chaps_outfit", 
        "leather_chaps_redux", 
        "mystic_leather", 
        "rugged_leather_sand", 
        "sweater"
    ], 
    "female":
    [
        "female-casual", 
        "female-lightarmor", 
        "female-ranger", 
        "female-tailcoat", 
        "female_outfit1", 
        "female_outfit2", 
        "female_outfit3", 
        "female_outfit4", 
        "female_outfit5", 
        "frilly-skirt", 
        "heavy-leather", 
        "outlander-black", 
        "outlander", 
        "rawhide_dress", 
        "rouge-blue", 
        "rouge", 
        "rustler", 
        "warrior-princess-black", 
        "warrior-princess"
    ]
}

const hair_colors: Array[String] = ["black", "brown", "blonde", "red"]
const skin_colors: Array[String] = ["FCE7D2", "F7D1C6", "F0CEAF", "E2A971", "C67B47", "7F5027"]

const RIGHT_UPPER = {"x": "r", "y": "back"}
const RIGHT_BOTTOM = {"x": "r", "y": "front"}
const LEFT_BOTTOM = {"x": "l", "y": "front"}
const LEFT_UPPER = {"x": "l", "y": "back"}

const locations: = {"village": 1, "forest": 2, "mansion": 3, "sunfall_shores": 4, "mount_gemma": 5, "cave": 6, "hidden_forest": 7, "moon": 8, "shack": 9, "vi_town": 10, "miscrian_jungle": 11}

const sk_locations = [1, 2, 3, 4, 5, 6, 7, 9]
const vi_locations = [10, 11]
const travel_agency_locations = [8]

const locations_additional = {
    "village": {
        1: "village", 
        2: "arena", 
        3: "church", 
        4: "miscrits_shop", 
        5: "items_shop", 
        6: "travel_agency", 
        7: "house", 
        8: "breeder", 
        9: "santas_workshop"
    }, 
    "forest": {
        1: "forest", 
        2: "forest", 
        3: "forest", 
        4: "forest"
    }, 
    "mansion": {
        1: "mansion", 
        2: "floor1", 
        3: "floor2", 
        4: "attic_middle_room", 
        5: "attic_right_room", 
        6: "attic_left_room"
    }, 
    "sunfall_shores": {
        1: "sunfall_shores", 
        2: "sunfall_shores", 
        3: "sunfall_shores", 
        4: "sunfall_shores"
    }, 
    "mount_gemma": {
        1: "mount_gemma", 
        2: "mount_gemma", 
        3: "mount_gemma", 
        4: "mount_gemma"
    }, 
    "cave": {
        1: "cave", 
        2: "cave", 
        3: "cave", 
        4: "cave"
    }, 
    "hidden_forest": {
        1: "hidden_forest"
    }, 
    "moon": {
        1: "moon", 
        2: "moon_cave"
    }, 
    "shack": {
        1: "floor1", 
        2: "floor2", 
        3: "upper_basement", 
        4: "lower_basement"
    }, 
    "vi_town": {
        1: "vi_town", 
        2: "arena", 
        3: "church", 
        4: "miscrits_shop", 
        5: "items_shop", 
        6: "travel_agency", 
        7: "house", 
        8: "house2", 
        9: "collectors_house"
    }, 
    "miscrian_jungle": {
        1: "miscrian_jungle", 
        2: "miscrian_jungle", 
        3: "miscrian_jungle", 
        4: "miscrian_jungle", 
    }
}

var special_data = {
    "village":
    {
        "village":
        {
            "points":
            {
                "none": LEFT_BOTTOM, 
                "forest": LEFT_BOTTOM, 
                "travel_agency": RIGHT_BOTTOM, 
                "miscrits_shop": RIGHT_BOTTOM, 
                "items_shop": RIGHT_BOTTOM, 
                "arena": RIGHT_BOTTOM, 
                "church": LEFT_BOTTOM, 
                "house": LEFT_BOTTOM, 
                "mansion": RIGHT_UPPER, 
                "sunfall_shores": RIGHT_UPPER, 
                "mount_gemma": RIGHT_BOTTOM, 
                "breeder": RIGHT_BOTTOM, 
                "vi_town": LEFT_UPPER, 
                "christmas": LEFT_BOTTOM
            }, 
            "base_footstep": "grass", 
            "header": "CHEADER_VILLAGE_VILLAGE"
        }, 
        "arena":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "concrete_grit", 
            "header": "CHEADER_VILLAGE_ARENA"
        }, 
        "church":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "rug", 
            "header": "CHEADER_VILLAGE_CHURCH"
        }, 
        "miscrits_shop":
        {
            "points":
            {
                "none": LEFT_UPPER, 
            }, 
            "base_footstep": "dirt", 
            "header": "CHEADER_VILLAGE_MISCRITS_SHOP"
        }, 
        "items_shop":
        {
            "points":
            {
                "none": LEFT_UPPER, 
            }, 
            "base_footstep": "concrete_grit", 
            "header": "CHEADER_VILLAGE_ITEMS_SHOP"
        }, 
        "travel_agency":
        {
            "points":
            {
                "none": LEFT_UPPER, 
            }, 
            "base_footstep": "rug", 
            "header": "CHEADER_VILLAGE_TRAVEL_AGENCY"
        }, 
        "house":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VILLAGE_HOUSE"
        }, 
        "breeder":
        {
            "points":
            {
                "none": LEFT_UPPER, 
            }, 
            "base_footstep": "rug", 
            "header": "CHEADER_VILLAGE_BREEDER"
        }, 
        "santas_workshop":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "Santa's Workshop"
        }, 
    }, 
    "forest":
    {
        "forest":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
                "area2": RIGHT_BOTTOM, 
                "area3": RIGHT_UPPER, 
                "area4": LEFT_UPPER, 
                "hidden_forest": LEFT_BOTTOM
            }, 
            "base_footstep": "grass", 
            "header": "CHEADER_FOREST", 
            "area_as_spawn_point": true
        }
    }, 
    "hidden_forest":
    {
        "hidden_forest":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "grass", 
            "header": "CHEADER_HIDDEN_FOREST", 
        }
    }, 
    "sunfall_shores":
    {
        "sunfall_shores":
        {
            "points":
            {
                "none": LEFT_BOTTOM, 
                "area2": LEFT_BOTTOM, 
                "area3": RIGHT_BOTTOM, 
                "area4": RIGHT_BOTTOM, 
            }, 
            "base_footstep": "sand", 
            "header": "CHEADER_SUNFALL_SHORES", 
            "area_as_spawn_point": true
        }, 
    }, 
    "mount_gemma":
    {
        "mount_gemma":
        {
            "points":
            {
                "none": LEFT_UPPER, 
                "area2": LEFT_UPPER, 
                "area3": RIGHT_UPPER, 
                "area4": LEFT_UPPER, 
                "cave": RIGHT_BOTTOM, 
                "shack": LEFT_BOTTOM
            }, 
            "base_footstep": "dirt", 
            "header": "CHEADER_MOUNT_GEMMA", 
            "area_as_spawn_point": true
        }, 
    }, 
    "mansion":
    {
        "mansion":
        {
            "points":
            {
                "none": LEFT_BOTTOM, 
                "floor1": RIGHT_BOTTOM, 
            }, 
            "base_footstep": "grass", 
            "header": "CHEADER_MANSION_MANSION"
        }, 
        "floor1":
        {
            "points":
            {
                "none": LEFT_UPPER, 
                "floor2": RIGHT_BOTTOM, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_MANSION_FLOOR1"
        }, 
        "floor2":
        {
            "points":
            {
                "none": LEFT_UPPER, 
                "attic_left": RIGHT_BOTTOM, 
                "attic_right": LEFT_BOTTOM, 
                "attic_middle": LEFT_BOTTOM
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_MANSION_FLOOR2"
        }, 
        "attic_middle_room":
        {
            "points":
            {
                "none": LEFT_BOTTOM, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_MANSION_ATTIC"
        }, 
        "attic_right_room":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_MANSION_ATTIC"
        }, 
        "attic_left_room":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_MANSION_ATTIC"
        }, 
    }, 
    "cave":
    {
        "cave":
        {
            "points":
            {
                "none": LEFT_UPPER, 
                "area2": RIGHT_UPPER, 
                "area3": LEFT_UPPER, 
                "area4": RIGHT_BOTTOM, 
            }, 
            "base_footstep": "gravel", 
            "header": "CHEADER_CAVE", 
            "area_as_spawn_point": true
        }
    }, 
    "moon":
    {
        "moon":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
                "right_1": RIGHT_BOTTOM, 
                "right_2": RIGHT_BOTTOM, 
                "right_3": RIGHT_BOTTOM, 
                "right_4": RIGHT_BOTTOM, 
                "mid_up_right_1": LEFT_BOTTOM, 
                "mid_up_right_2": LEFT_BOTTOM, 
                "mid_bottom_left": RIGHT_UPPER, 
                "mid_up_left": RIGHT_BOTTOM, 
                "left_1": LEFT_BOTTOM
            }, 
            "base_footstep": "concrete", 
            "header": "CHEADER_MOON"
        }, 
        "moon_cave":
        {
            "points":
            {
                "none": RIGHT_BOTTOM, 
                "right_1": LEFT_UPPER, 
                "right_2": LEFT_UPPER, 
                "right_3": LEFT_UPPER, 
                "right_4": LEFT_UPPER, 
                "mid_up_right_1": RIGHT_UPPER, 
                "mid_up_right_2": RIGHT_UPPER, 
                "mid_bottom_left": LEFT_BOTTOM, 
                "mid_up_left": LEFT_UPPER, 
                "left_1": RIGHT_UPPER
            }, 
            "base_footstep": "concrete", 
            "header": "CHEADER_MOON_CAVE"
        }
    }, 
    "shack":
    {
        "floor1":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
                "stairs": LEFT_BOTTOM, 
                "trap": LEFT_BOTTOM, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_SHACK_FLOOR1"
        }, 
        "floor2":
        {
            "points":
            {
                "none": RIGHT_BOTTOM, 
                "stairs": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_SHACK_FLOOR2"
        }, 
        "upper_basement":
        {
            "points":
            {
                "none": RIGHT_BOTTOM, 
                "stairs": LEFT_BOTTOM, 
                "trap": LEFT_BOTTOM, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_SHACK_UPPER_BASEMENT"
        }, 
        "lower_basement":
        {
            "points":
            {
                "none": RIGHT_BOTTOM, 
                "stairs": LEFT_BOTTOM, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_SHACK_LOWER_BASEMENT"
        }
    }, 
    "miscrian_jungle":
    {
        "miscrian_jungle":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
                "area2": RIGHT_BOTTOM, 
                "area3": RIGHT_UPPER, 
                "area4": LEFT_UPPER, 
                "temple": LEFT_BOTTOM, 
            }, 
            "base_footstep": "leaves", 
            "header": "CHEADER_MISCRIAN_JUNGLE", 
            "area_as_spawn_point": true
        }, 
    }, 
    "vi_town":
    {
        "vi_town":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
                "arena": RIGHT_BOTTOM, 
                "church": LEFT_BOTTOM, 
                "miscrits_shop": RIGHT_BOTTOM, 
                "items_shop": RIGHT_BOTTOM, 
                "travel_agency": LEFT_BOTTOM, 
                "house": RIGHT_BOTTOM, 
                "collectors_house": LEFT_BOTTOM, 
                "monks_mountain": RIGHT_BOTTOM, 
                "miscrian_jungle": LEFT_BOTTOM, 
                "village": RIGHT_UPPER

            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_VI_TOWN", 
        }, 
        "arena":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "concrete_grit", 
            "header": "CHEADER_VI_TOWN_ARENA", 
        }, 
        "church":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "concrete_grit", 
            "header": "CHEADER_VI_TOWN_CHURCH", 
        }, 
        "miscrits_shop":
        {
            "points":
            {
                "none": LEFT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_MISCRITS_SHOP", 
        }, 
        "items_shop":
        {
            "points":
            {
                "none": LEFT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_ITEMS_SHOP", 
        }, 
        "travel_agency":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_TRAVEL_AGENCY", 
        }, 
        "house":
        {
            "points":
            {
                "none": LEFT_UPPER, 
                "2nd_floor": LEFT_BOTTOM
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_HOUSE", 
        }, 
        "house2":
        {
            "points":
            {
                "none": RIGHT_BOTTOM, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_HOUSE2", 
        }, 
        "collectors_house":
        {
            "points":
            {
                "none": RIGHT_UPPER, 
            }, 
            "base_footstep": "wood", 
            "header": "CHEADER_VI_TOWN_COLLECTORS_HOUSE", 
        }, 
    }
}

var dialogue_data = {}


const traits = {
  10: {
    "LEFT": {
      "name": "CTRAITS_SCHOLARLY", 
      "description": "CTRAITS_SCHOLARLY_DESC", 
      "icon": "Scholarly"
    }, 
    "RIGHT": {
      "name": "CTRAITS_RIGHTEOUS", 
      "description": "CTRAITS_RIGHTEOUS_DESC", 
      "icon": "Righteous"
    }
  }, 
  30: {
    "LEFT": {
      "name": "CTRAITS_ENERGIZED", 
      "description": "CTRAITS_ENERGIZED_DESC", 
      "icon": "Energized"
    }, 
    "RIGHT": {
      "name": "CTRAITS_SCHOLARLY", 
      "description": "CTRAITS_SCHOLARLY_DESC", 
      "icon": "Scholarly"
    }
  }, 
  50: {
    "LEFT": {
      "name": "CTRAITS_SCHOLARLY", 
      "description": "CTRAITS_SCHOLARLY_DESC", 
      "icon": "Scholarly"
    }, 
    "RIGHT": {
      "name": "CTRAITS_FORTUNE", 
      "description": "CTRAITS_FORTUNE_DESC", 
      "icon": "Fortune"
    }
  }, 
  100: {
    "LEFT": {
      "name": "CTRAITS_SEARCHER", 
      "description": "CTRAITS_SEARCHER_DESC", 
      "icon": "Searcher"
    }, 
    "RIGHT": {
      "name": "CTRAITS_SCHOLARLY", 
      "description": "CTRAITS_SCHOLARLY_DESC", 
      "icon": "Scholarly"
    }
  }, 
  150: {
    "LEFT": {
      "name": "CTRAIRS_MASTER", 
      "description": "CTRAIRS_MASTER_DESC", 
      "icon": "Master"
    }, 
    "RIGHT": {
      "name": "CTRAIRS_FRIENDLY", 
      "description": "CTRAIRS_FRIENDLY_DESC", 
      "icon": "Friendly"
    }
  }, 
  200: {
    "LEFT": {
      "name": "CTRAITS_WISHES", 
      "description": "CTRAITS_WISHES_DESC", 
      "icon": "Wishes"
    }, 
    "RIGHT": {
      "name": "CTRAIRS_HUNTER", 
      "description": "CTRAIRS_HUNTER_DESC", 
      "icon": "Hunter"
    }
  }, 
  300: {
    "LEFT": {
        "name": "CTRAITS_TELEPORT", 
        "description": "CTRAITS_TELEPORT_DESC", 
        "icon": "Teleport"
    }, 
    "RIGHT": {
        "name": "CTRAITS_VIRTUE", 
        "description": "CTRAITS_VIRTUE_DESC", 
        "icon": "Virtue"
    }
  }, 
  400: {
    "LEFT": {
    "name": "CTRAITS_ABUNDANCE", 
    "description": "CTRAITS_ABUNDANCE_DESC", 
    "icon": "spawn"
  }, 
  "RIGHT": {
    "name": "CTRAITS_BREEDER", 
    "description": "CTRAITS_BREEDER_DESC", 
    "icon": "breeder"
    }
  }, 
  500: {
    "LEFT": {
    "name": "Gladiator", 
    "description": "More rewards per Platinum Arena battle", 
    "icon": "gladiator"
  }, 
  "RIGHT": {
    "name": "Riches", 
    "description": "Double rewards from Community Chest", 
    "icon": "riches"
    }
  }
}

const converted_npc_name_offsets = {
 "arena_master": {"x": 20, "y": -130}, 
 "battle_arena_master": {"x": 33, "y": -150}, 
 "collector": {"x": 50, "y": -190}, 
 "forest_guard": {"x": 40, "y": -90}, 
 "items_shopkeeper": {"x": 15, "y": -150}, 
 "magicite_commander": {"x": 10, "y": -150}, 
 "magicite_general": {"x": 55, "y": -150}, 
 "magicite_overseer": {"x": 30, "y": -150}, 
 "mansion_guard": {"x": 20, "y": -150}, 
 "miscrit_collector": {"x": 50, "y": -190}, 
 "miscrit_trainer": {"x": 15, "y": -150}, 
 "platinum_arena_master": {"x": 20, "y": -130}, 
 "relic_shopkeeper": {"x": 15, "y": -150}, 
 "sunfall_guide": {"x": 10, "y": -150}, 
 "sunfall_village_greeter": {"x": 33, "y": -150}, 
 "the_wishing_well": {"x": 15, "y": -150}, 
 "travel_agency_representative": {"x": 20, "y": -110}
}

const converted_npc_name_to_talk_achievement = {
    "forest_explorer_1": "forest_explorer", 
    "forest_explorer_2": "forest_explorer", 
    "forest_explorer_3": "forest_explorer", 
    "forest_explorer_4": "forest_explorer", 
    "gemma_explorer_1": "gemma_explorer", 
    "gemma_explorer_2": "gemma_explorer", 
    "gemma_explorer_3": "gemma_explorer", 
    "miscrian_scholar": "miscrian_scholar", 
    "moon_mysterious_tablet_1": "mysterious_tablet_i", 
    "moon_mysterious_tablet_2": "mysterious_tablet_ii", 
    "moon_mysterious_tablet_3": "mysterious_tablet_iii", 
    "vi_miscrian_scholar": "vi_miscrian_scholar", 
    "mysterious_stranger": "mysterious_stranger", 
}


const xps: Dictionary[int, int] = {1: 10, 2: 14, 3: 20, 4: 29, 5: 39, 6: 51, 7: 64, 8: 80, 9: 97, 10: 115, 11: 135, 12: 157, 13: 180, 14: 205, 15: 231, 16: 258, 17: 287, 18: 317, 19: 349, 20: 382, 21: 416, 22: 451, 23: 488, 24: 527, 25: 566, 26: 607, 27: 649, 28: 692, 29: 737, 30: 783, 31: 830, 32: 878, 33: 928, 34: 979, 35: 1031}

const available_campaigns: Dictionary = {
    "forest": {
        "map": "forest", 
        "name": "CCAMPAIGN_NAME_1", 
        "min_level": 0, 
        "points": [
            {"name": "CCAMPAIGN_1POINT1", "background": "forest1", "sound": "forest"}, 
            {"name": "CCAMPAIGN_1POINT2", "background": "forest1", "sound": "forest"}, 
            {"name": "CCAMPAIGN_1POINT3", "background": "forest2", "sound": "forest"}, 
            {"name": "CCAMPAIGN_1POINT4", "background": "forest2", "sound": "forest"}, 
            {"name": "CCAMPAIGN_1POINT5", "background": "forest2", "sound": "forest"}, 
            {"name": "CCAMPAIGN_1POINT6", "background": "forest3", "sound": "forest"}, 
            {"name": "CCAMPAIGN_1POINT7", "background": "forest3", "sound": "forest_magicite"}, 
            {"name": "CCAMPAIGN_1POINT8", "background": "forest3", "sound": "forest_magicite"}, 
            {"name": "CCAMPAIGN_1POINT9", "background": "forest4", "sound": "forest_magicite"}, 
            {"name": "CCAMPAIGN_1POINT10", "background": "forest4", "sound": "forest_elementum"}
        ]
    }, 
    "mount_gemma": {
        "map": "mount_gemma", 
        "name": "CCAMPAIGN_NAME_2", 
        "min_level": 150, 
        "points": [
            {"name": "CCAMPAIGN_2POINT1", "background": "mountain6", "sound": "mount_gemma"}, 
            {"name": "CCAMPAIGN_2POINT2", "background": "mountain1", "sound": "mount_gemma"}, 
            {"name": "CCAMPAIGN_2POINT3", "background": "mountain1", "sound": "mount_gemma"}, 
            {"name": "CCAMPAIGN_2POINT4", "background": "mountain1", "sound": "mount_gemma"}, 
            {"name": "CCAMPAIGN_2POINT5", "background": "mountain3", "sound": "mount_gemma"}, 
            {"name": "CCAMPAIGN_2POINT6", "background": "mountain7", "sound": "mount_gemma"}, 
            {"name": "CCAMPAIGN_2POINT7", "background": "mountain7", "sound": "mount_gemma_magicite"}, 
            {"name": "CCAMPAIGN_2POINT8", "background": "mountain3", "sound": "mount_gemma_magicite"}, 
            {"name": "CCAMPAIGN_2POINT9", "background": "mountain3", "sound": "mount_gemma_magicite"}, 
            {"name": "CCAMPAIGN_2POINT10", "background": "mountain4", "sound": "mount_gemma_elementum"}
        ]
    }, 
    "sunfall_shores": {
        "map": "sunfall_shores", 
        "name": "CCAMPAIGN_NAME_3", 
        "min_level": 300, 
        "points": [
            {"name": "CCAMPAIGN_3POINT1", "background": "sunfall_shores1", "sound": "sunfall_shores"}, 
            {"name": "CCAMPAIGN_3POINT2", "background": "sunfall_shores1", "sound": "sunfall_shores"}, 
            {"name": "CCAMPAIGN_3POINT3", "background": "sunfall_shores1", "sound": "sunfall_shores"}, 
            {"name": "CCAMPAIGN_3POINT4", "background": "sunfall_shores2", "sound": "sunfall_shores"}, 
            {"name": "CCAMPAIGN_3POINT5", "background": "sunfall_shores2", "sound": "sunfall_shores"}, 
            {"name": "CCAMPAIGN_3POINT6", "background": "sunfall_shores3", "sound": "sunfall_shores"}, 
            {"name": "CCAMPAIGN_3POINT7", "background": "sunfall_shores3", "sound": "sunfall_shores_magicite"}, 
            {"name": "CCAMPAIGN_3POINT8", "background": "sunfall_shores3", "sound": "sunfall_shores_magicite"}, 
            {"name": "CCAMPAIGN_3POINT9", "background": "sunfall_shores4", "sound": "sunfall_shores_magicite"}, 
            {"name": "CCAMPAIGN_3POINT10", "background": "sunfall_shores4", "sound": "sunfall_shores_elementum"}
        ]
    }
}

const campaigns = {0: "forest", 101: "mount_gemma", 201: "sunfall_shores"}
const campaigns_order = ["forest", "mount_gemma", "sunfall_shores"]
const campaign_reversed = {"forest": 0, "mount_gemma": 101, "sunfall_shores": 201}
const CAMPAIGN_LAST_LEVEL = 300

var sprite_offsets: Dictionary = {}

func load_json() -> void :
    var file = FileAccess.open("res://json/ready_offsets.json", FileAccess.READ)
    if file == null:
        return
    sprite_offsets = str_to_var(file.get_as_text())
    file.close()
