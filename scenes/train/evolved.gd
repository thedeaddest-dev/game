extends PopupMain
class_name Evolved

signal continue_btn


func setup(miscrit: PlayerMiscrit):
    SoundManager.play_once("ui/train_evolve")
    %miscrit.texture = null
    %miscrit.setup(miscrit)
    %bgimage.texture = miscrit.metadata.get_bg()
    %message.text = (
        tr("UTRAIN_EVOLVED_IS_N0W_EVOLUTION") % [miscrit.get_name(miscrit.get_evo() - 1), miscrit.get_evo() + 1]
    )
    %message._update_font_size()
    %content_text.text = tr("UTRAIN_EVOLVED_UNLOCKED_RELIC_SLOT") % miscrit.get_name(miscrit.get_evo() - 1)


func _on_continue_pressed() -> void :
    super._on_exit_pressed()
    continue_btn.emit()
