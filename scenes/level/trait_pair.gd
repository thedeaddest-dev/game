extends Control
class_name TraitPair

var left: Dictionary
var right: Dictionary
var level: int

func _ready() -> void :
    Server.Player.trait_unlocked.connect(setup_pair)

func setup(_level: int, _left: Dictionary, _right: Dictionary):
    level = _level
    left = _left
    right = _right
    setup_pair()


func setup_pair():
    %left.unlocked = Server.Player.left_traits.has(level)
    %left.opposite_unlocked = Server.Player.right_traits.has(level)
    %left.setup(level, left)
    %right.opposite_unlocked = Server.Player.left_traits.has(level)
    %right.unlocked = Server.Player.right_traits.has(level)
    %right.setup(level, right)
    %rank.text = "%d" % level

    if Server.Player.level < level:
        %left.disable_trait()
        %right.disable_trait()
        %rankbg.modulate = Color(0.7, 0.7, 0.7, 0.9)
