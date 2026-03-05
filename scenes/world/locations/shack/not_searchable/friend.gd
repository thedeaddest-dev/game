extends Node2D

func _ready() -> void :
    var hour: int = Time.get_datetime_dict_from_system()["hour"]
    self.visible = (hour == 3 and randi_range(500, 665) == 666)
