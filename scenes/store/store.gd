extends PopupMain
class_name Store

@onready var grid = %items

var tab: String
var items = []
var curr_items = []

func _ready():
    super._ready()

    for node in %tabs.get_children():
        node.pressed.connect(_select_tab.bind(node.name))

    for node in %currencies.get_children():
        node.login_ready()

func setup(_tab: String):
    tab = _tab
    await load_store()
    _select_tab(tab)


func load_store():
    var res = await Server.rpc_call("get_store")
    if not res["success"]:
        Main.show_popup("There was an error fetching Store information")
    else:
        items = res["data"]
        %progress.visible = false

        if Google.connected:
            Google.billing_client.query_purchases.connect(_on_query_purchases)
            Google.billing_client.queryPurchases("inapp")

func _on_query_purchases(res):
    if res["purchases_list"].size() > 0:
        %progress.visible = true
        %items.visible = false
        %Label.text = "Processing pending purchases..."

    for purchase in res["purchases_list"]:
        await process_pending_purchase(purchase)

    %progress.visible = false
    %items.visible = true

func process_pending_purchase(purchase: Dictionary):
    if purchase.purchase_state == 1:
        var res = await Server.rpc_call("verify_google_receipt", {"token": purchase.purchase_token, "productId": purchase.products[0]}, true)
        if not res["success"]:
            Main.show_popup("There was an error finalizing your purchase, contact Discord support")
        else:
            credit_item(purchase.products[0])

func credit_item(id: String):
    var item_id = items.find_custom( func(item): return item.id == id)
    var item = items[item_id]
    var popup: CurrencyReward = load("res://scenes/popup/currency_reward.tscn").instantiate()
    UiManager.add_node_to_ui(popup)
    popup.setup(null, {"type": "purchase", "currency": item.type, "amount": item.amount})

func toggle_tabs():
    for node in %tabs.get_children():
        node.selected = node.name == tab
        node.setup()


func _select_tab(_tab: String):
    tab = _tab
    toggle_tabs()

    match tab:
        "platinum":
            await display("platinum")
        "gems":
            await display("gems")
        "gold":
            await display("gold")
        _:
            pass


func display(type: String):
    clear_items()
    var curr = items.filter( func(item): return item.type == type)
    for item in curr:
        var item_panel: StoreItem = load("res://scenes/store/store_item.tscn").instantiate()
        grid.add_child(item_panel)
        item_panel.setup(item)


func clear_items():
    for item in grid.get_children():
        item.queue_free()


func _on_close_pressed() -> void :
    super._on_exit_pressed()
