extends PopupMain
class_name NewAbilities

signal continue_btn


func setup(miscrit: PlayerMiscrit, from: int):
    SoundManager.play_once("ui/new_skill")
    var abilities: Array[Ability] = []
    for ability in miscrit.metadata.abilities:
        if ability.level > from and ability.level <= miscrit.level:
            abilities.append(ability)

    abilities.reverse()
    if len(abilities) == 1:
        %message.text = tr("UTRAIN_NEW_ABILITIES_HAS_LEARNED_ONE_ABILITY") % miscrit.get_name(from / 10.0)
    else:
        %message.text = (
            tr("UTRAIN_NEW_ABILITIES_HAS_LEARNED_FEW_ABILITIES") % [miscrit.get_name(from / 10.0), len(abilities)]
        )
    %message._update_font_size()

    if len(abilities) >= 1:
        %row1.get_child(0).visible = true
        %row1.get_child(0).end = len(abilities) == 1
        %row1.get_child(0).setup(abilities[0], miscrit)
    if len(abilities) >= 2:
        %row1.get_child(1).visible = true
        %row1.get_child(1).end = len(abilities) >= 2
        %row1.get_child(1).setup(abilities[1], miscrit)
    if len(abilities) >= 3:
        %row2.get_child(0).visible = true
        %row2.get_child(0).end = len(abilities) == 3
        %row2.get_child(0).setup(abilities[2], miscrit)
    if len(abilities) == 4:
        %row2.get_child(1).visible = true
        %row2.get_child(1).end = len(abilities) == 4
        %row2.get_child(1).setup(abilities[3], miscrit)


func _on_continue_pressed():
    super._on_exit_pressed()
    continue_btn.emit()
