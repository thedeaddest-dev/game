extends Control
class_name Traits

var reset
var noreset

func _ready():
    %rank.text = str(Server.Player.level)
    %rank.update()
    setup()


func setup():
    reset = %reset
    noreset = %noreset
    %pairs.remove_child(reset)
    %pairs.remove_child(noreset)
    for level in Constants.traits.keys():
        var pair: TraitPair = load("res://scenes/level/trait_pair.tscn").instantiate()
        pair.setup(level, Constants.traits[level]["LEFT"], Constants.traits[level]["RIGHT"])
        %pairs.add_child(pair)

    %pairs.add_child(reset)
    %pairs.add_child(noreset)
    reset.visible = Server.Player.trait_reset
    noreset.visible = !Server.Player.trait_reset

func _on_close_pressed() -> void :
    owner.on_close()


func _on_reset_pressed() -> void :
    await Main.show_popup(
        tr("ULEVEL_TRAITS_RESET_POPUP_MESSAGE"), 
        tr("ULEVEL_TRAITS_RESET"), 
        tr("GYES"), 
        true, 
        tr("GNO"), 
        reset_traits, 
        func(): return
    )

func reset_traits():
    UiManager.block_all_inputs("reset_traits")
    var res = await Server.rpc_call("reset_traits", {}, true)
    if not res["success"]:
        await Main.show_popup(tr("ULEVEL_TRAITS_RESET_POPUP_ERROR"))
    else:
        reset.visible = false
        noreset.visible = true
        Server.Player.reset_traits()
        await Main.show_popup(tr("ULEVEL_TRAITS_RESET_POPUP_SUCCESS"))
    UiManager.release_inputs_block("reset_traits")
