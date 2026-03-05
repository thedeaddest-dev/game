class_name Item

var id: String
var name: String
var desc: String
var price: int
var quantity: int

func _init(dict: Dictionary, _quantity: int = 0) -> void :
    id = dict["id"]
    name = dict["name"]
    desc = dict["desc"]
    price = dict.get("price", 0)

    quantity = _quantity

func duplicate(_quantity: int) -> Item:
    return Item.new(
        {
            "id": id, 
            "name": name, 
            "desc": desc
        }, 
        _quantity
    )
