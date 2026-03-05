extends Panel

signal evo_clicked(evo_id: int)


func update(miscrit: Miscrit):
    %element_icon.element = miscrit.element
    %element_icon.update()

    for i in range(4):
        var evo: MiscripediaAvatar = %Evos.get_child(i)
        evo.setup(miscrit, i)
        evo.evo_clicked.connect( func(): evo_clicked.emit(i))
    self.visible = true


func hide_all():
    for i in range(4):
        var evo: MiscripediaAvatar = %Evos.get_child(i)
        evo.texture_normal = load("res://assets/scenes/miscripedia/MiscritUnknown%s.png" % [i + 1])
        for our_signal in evo.evo_clicked.get_connections():
            evo.evo_clicked.disconnect(our_signal["callable"])
    self.visible = false
