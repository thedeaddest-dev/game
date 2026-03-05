extends TextureButton
class_name BenchedMiscritSmall

@export var show_rating: bool = false

func setup(miscrit: BattleMiscrit):
    %avatar.show_rating = show_rating
    %avatar.setup(miscrit)
    %hp.setup(miscrit)

func lock():
    %avatar.lock()

func unlock():
    %avatar.unlock()
