extends PopupMain
class_name TravelAgency

var idx = 0
var locations: Array

func _ready():
    super._ready()
    await Utils.sleep(0.5)
    var res = await Server.rpc_call("get_travel_agency", {}, true)
    if not res["success"]:
        Main.show_popup(tr("UAGENCY_LOAD_FAILED"))
        super._on_exit_pressed()
    else:
        locations = res["data"]
        setup()

func setup():
    %loading.visible = false
    var location = locations[idx]
    %card_front.texture_normal = load("res://assets/scenes/travelagency/%s.jpg" % location.id)
    %card_back.texture_normal = load("res://assets/scenes/travelagency/%s_back.jpg" % location.id)
    %card_front.visible = true
    %card_back.visible = true

    %purchase.visible = !location.unlocked
    %travel.visible = location.unlocked
    %price.text = tr("UAGENCY_PURCHASE_FOR") % location.price

func purchase():
    var location = locations[idx]
    if Server.Player.platinum < location.price:
        Main.show_popup("You have insufficient Platinum balance to unlock this location")
        return

    Main.show_popup(
        tr("UAGENCY_ARE_YOU_SURE_YOU_WANT_TO_PURCHASE") % [location.name, location.price], 
        tr("GCONFIRM"), tr("GYES"), true, tr("GNO"), _on_purchase_confirm, func(): return
    )

func _on_purchase_confirm():
    var location = locations[idx]
    UiManager.block_all_inputs("purchase")
    %purchase.toggle_loading()
    var res = await Server.rpc_call("buy_location", {"locationId": location.id}, true)
    if not res["success"]:
        Main.show_popup(tr("UAGENCY_UNLOCKING_ERROR"))
    else:
        location.unlocked = true
        %purchase.visible = false
        %travel.visible = true
        Server.Player.set_prop("platinum", Server.Player.platinum - location.price)
        Server.Player.tickets[location.id] = true
    %purchase.toggle_loading()
    UiManager.release_all_inputs_block()


func _on_travel_pressed() -> void :
    var location = locations[idx]
    WorldManager.update_user_location(location.id, 1)

func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_card_back_pressed() -> void :
    if %rotate_animator.is_playing():
        return
    %rotate_animator.play("rotate_back")


func _on_card_front_pressed() -> void :
    if %rotate_animator.is_playing():
        return
    %rotate_animator.play("rotate")
