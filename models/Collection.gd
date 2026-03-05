class_name Collection

var id: int
var name: String
var mids: Array
var miscrits: Array[Miscrit]
var reward_type: String
var reward_id: String
var qty: int
var completed: bool

func _init(data: Dictionary, _completed: bool) -> void :
    id = data.i
    name = data.n
    reward_type = data.rt
    reward_id = data.ri
    completed = _completed
    qty = data.q

    for _id in data.m:
        mids.append(int(_id))
        miscrits.append(Server.MiscritDict[int(_id)])
