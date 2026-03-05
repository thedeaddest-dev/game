extends TextureRect
class_name MiscripedaStat

const CHUNKS_PATH = "res://assets/scenes/miscripedia/chunks/"
const ICON_TO_CHUNKTAINER = {"ea": "e", "ed": "e", "pa": "p", "pd": "p"}
const STATS_NUM = {"Weak": 1, "Moderate": 2, "Strong": 3, "Max": 4, "Elite": 5}


func update(stat_name: String, stat_type: String):
    var prefix = ICON_TO_CHUNKTAINER.get(stat_name, stat_name)
    self.texture = load("res://assets/scenes/common/stats/%s.png" % [stat_name])
    %over.texture = load(CHUNKS_PATH + prefix + "_chunktainer.png")
    %stat.texture = load(CHUNKS_PATH + prefix + "_chunk.png")
    %stat.size.x = STATS_NUM[stat_type] * 15
