extends Control
class_name ChecklistBox


func setup(miscrit: Miscrit, evo_id: int):
    %miscrit.setup(miscrit)
    %found1.visible = evo_id >= 0
    %found2.visible = evo_id >= 1
    %found3.visible = evo_id >= 2
    %found4.visible = evo_id >= 3

    %unknown1.visible = evo_id < 0
    %unknown2.visible = evo_id < 1
    %unknown3.visible = evo_id < 2
    %unknown4.visible = evo_id < 3
