extends Node
class_name DailyQuest

var id: int
var aid: int
var desc: String
var progress: int
var count: int
var reward: String
var amount: int

func _init(data: Dictionary):
    id = data["id"]
    aid = data["aid"]
    desc = data["desc"]
    progress = data.get("progress", 0)
    count = data["count"]
    reward = data["reward"]
    amount = data["amount"]

func get_display_desc():

    var tr_key: String = "DQ_%d_D" % [aid]
    var tr_text: String = tr(tr_key)
    if tr_key == tr_text:

        return desc
    return tr_text
