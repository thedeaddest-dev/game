extends HBoxContainer
class_name TrainBenefit

func setup(benefit: Dictionary):
    %icon.texture = load("res://assets/scenes/train/%s.png" % benefit.icon)
    %text.text = benefit.label
