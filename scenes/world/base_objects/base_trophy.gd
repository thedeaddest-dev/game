extends Node2D

func _ready():
    get_node("trophy").texture = load("res://assets/scenes/world/locations/village/interiors/%s_trophy.png" % [self.name])
