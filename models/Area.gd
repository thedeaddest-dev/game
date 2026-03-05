class_name Area

var id: int
var name: String


func _init(data: Dictionary) -> void :
    id = data["area_id"]
    name = data["name"].to_lower().replace(" ", "_")
