extends Control
class_name StoreItem

var item: Dictionary
var timer: Timer

func setup(_item: Dictionary):
    item = _item
    %icon.texture = load("res://assets/scenes/store/%s.png" % item.id)
    %amount.text = "%d" % item.amount
    %item.text = item.type.to_pascal_case()
    %buy.text = "$%.2f" % (item.price - 0.01)

func credit_item():
    var popup: CurrencyReward = load("res://scenes/popup/currency_reward.tscn").instantiate()
    UiManager.add_node_to_ui(popup)
    popup.setup(null, {"type": "purchase", "currency": item.type, "amount": item.amount})

func _on_buy_pressed() -> void :
    if !OS.has_feature("mobile"):
        _on_steam_purchase()
    else:
        if OS.has_feature("android"):
            _on_android_purchase()
        else:
            _on_apple_purchase()

func _on_android_purchase():
    %buy.toggle_loading()
    UiManager.block_all_inputs("buy")

    Google.billing_client.query_product_details.connect(_on_query_product_details_response)
    Google.billing_client.queryProductDetails([item.id], "inapp")

func _on_query_product_details_response(products: Dictionary):
    Google.billing_client.purchase_updated.connect(_on_android_updated)
    Google.billing_client.purchase_error.connect(_on_purchase_error)
    Google.billing_client.purchase_cancelled.connect(_on_purchase_error)
    Google.billing_client.purchase_update_error.connect(_on_purchase_update_error)
    Google.billing_client.purchase([item.id], false)

func _on_apple_purchase():
    if !Apple.appstore:
        Main.show_popup("App store purchase not enabled")
        return

    %buy.toggle_loading()
    UiManager.block_all_inputs("buy")

    var res = await Apple.appstore.request_product_info({"product_ids": [item.id]})
    await Utils.sleep(2)
    if res != OK:
        Main.show_popup("Failed to fetch product info")
        UiManager.release_all_inputs_block()
        %buy.toggle_loading()
        return

    timer = Timer.new()
    timer.wait_time = 1
    timer.timeout.connect(check_apple_events)
    add_child(timer)
    timer.start()

    Apple.appstore.purchase({"product_id": item.id})

func _on_steam_purchase():
    if !SteamEngine.api.isOverlayEnabled():
        Main.show_popup("Please enable Steam overlay in Steam settings to complete purchase")
        return

    UiManager.block_all_inputs("buy")
    SteamEngine.api.microtransaction_auth_response.connect(_on_steam_authorization)
    var res = await Server.rpc_call("init_steam_txn", {"itemId": item.id}, true)
    if not res["success"]:
        UiManager.release_all_inputs_block()
        Main.show_popup("There was an error attempting your purchase")
        SteamEngine.api.microtransaction_auth_response.disconnect(_on_steam_authorization)


func _on_steam_authorization(_app_id: int, order_id: int, authorized: bool):
    if not authorized:
        Main.show_popup("Purchase was cancelled")
    else:
        var res = await Server.rpc_call("finalize_steam_txn", {"orderId": order_id}, true)
        if not res["success"]:
            Main.show_popup("There was an error finalizing your purchase, contact Discord support")
        else:
            credit_item()
    SteamEngine.api.microtransaction_auth_response.disconnect(_on_steam_authorization)
    UiManager.release_all_inputs_block()

func _on_apple_confirm(event: Variant):
    timer.stop()
    remove_child(timer)

    if not event or event.get("result", "") != "ok":
        Main.show_popup("There was an error attempting your purchase")
        %buy.toggle_loading()
        UiManager.release_all_inputs_block()
        return

    var res = await Server.rpc_call("verify_apple_receipt", {"receipt": event.receipt.receipt})
    if not res["success"]:
        Main.show_popup("There was an error finalizing your purchase, contact Discord support")
    else:
        credit_item()
    %buy.toggle_loading()
    UiManager.release_all_inputs_block()

func check_apple_events():
    while Apple.appstore.get_pending_event_count() > 0:
        var event = Apple.appstore.pop_pending_event()
        if event.result == "error":
            _on_apple_timeout()
        elif event.result == "ok":
            match event.type:
                "purchase":
                    _on_apple_confirm(event)

func _on_android_updated(result: Dictionary):
    var purchase = result["purchases_list"][0]
    var res = await Server.rpc_call("verify_google_receipt", {"token": purchase.purchase_token, "productId": item.id})
    if not res["success"]:
        Main.show_popup("There was an error finalizing your purchase, contact Discord support")
    else:
        credit_item()
    disconnect_google()
    %buy.toggle_loading()
    UiManager.release_all_inputs_block()

func _on_purchase_update_error(res):
    disconnect_google()
    Main.show_popup("Failed to update Purchase")
    UiManager.release_all_inputs_block()
    %buy.toggle_loading()

func _on_purchase_error(res):
    disconnect_google()
    Main.show_popup("An error occured while attempting the Purchase")
    UiManager.release_all_inputs_block()
    %buy.toggle_loading()


func _on_apple_timeout():
    timer.stop()
    remove_child(timer)

    Main.show_popup("An error occured while making the Purchase")

    %buy.toggle_loading()
    UiManager.release_all_inputs_block()

func disconnect_google():
    Google.billing_client.query_product_details.disconnect(_on_query_product_details_response)
    Google.billing_client.purchase_updated.disconnect(_on_android_updated)
    Google.billing_client.purchase_error.disconnect(_on_purchase_error)
    Google.billing_client.purchase_cancelled.disconnect(_on_purchase_error)
    Google.billing_client.purchase_update_error.disconnect(_on_purchase_update_error)
