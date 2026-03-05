class_name Location

var id: int
var name: String
var areas: Array[Area]


func _init(data: Dictionary) -> void :
    id = data["id"]
    name = data["name"].to_lower().replace(" ", "_")
