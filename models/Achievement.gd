class_name Achievement

var id: int
var name: String
var desc: String
var count: int
var currency: String
var amount: int
var completed: bool
var progress: int
var metadata: Variant

func _init(data: Dictionary) -> void :
    id = data["id"]
    name = data["name"]
    desc = data["desc"]
    count = data["count"]
    currency = data["reward"].keys()[0]
    amount = data["reward"][currency]
    completed = data.get("completed", false)
    progress = data.get("progress", 0)
    metadata = data.get("data", null)

func get_display_name():
    var tr_key: String = "F_%d_N" % id
    var tr_text: String = tr(tr_key)
    if tr_key == tr_text:

        return name
    return tr_text

func get_display_desc():
    var tr_key: String = "F_%d_D" % id
    var tr_text: String = tr(tr_key)
    if tr_key == tr_text:

        return desc
    return tr_text
