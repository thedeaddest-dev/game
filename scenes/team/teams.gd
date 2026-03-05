extends PopupMain

@onready var cards_vbox: VBoxContainer = $bg / popup / cards_vbox
@onready var save_button: Button = $bg / popup / HBoxContainer / save
@onready var load_button: Button = $bg / popup / HBoxContainer / load
@onready var add_button: Button = $bg / popup / HBoxContainer / add

var save_data: Array
var page: int = 0

var team_node
var selected_card_node

func _ready() -> void :
    super ()
    %up.disable()
    %down.disable()
    team_node = Ui.get_node("Team")
    load_player_teams()

func load_player_teams():
    if ! await Server.Player.load_teams():
        return
    Server.Player.update_saved_teams()
    save_data = Server.Player.teams.duplicate(true)
    %progress.visible = false
    %cards_vbox.visible = true
    setup()
    connect_signals()

func connect_signals():
    for child in cards_vbox.get_children():
        child.delete_card.connect(delete_card_at_index)
        child.new_name_applied.connect(new_name_for_card.bind(child))
        child.get_node("%check_box").toggled.connect(card_toggled.bind(child))

func new_name_for_card(new_name: String, card_node):
    save_data[card_node.self_index]["name"] = new_name
    setup()

func delete_card_at_index(index: int) -> void :
    save_data.pop_at(index)
    if save_data.size() <= (page * 3) and page > 0:
        page -= 1
    untoggle_all_cards()
    toggle_save_load(false)
    setup()

func card_toggled(toggle: bool, card_node) -> void :
    untoggle_all_cards()
    if toggle:
        card_node.self_modulate = Color.GREEN * 0.5 + Color.WHITE * 0.5
        selected_card_node = card_node
        selected_card_node.get_node("%check_box").set_pressed_no_signal(true)
    toggle_save_load(toggle)

func toggle_save_load(toggle: bool):
    save_button.call("enable" if toggle else "disable")
    load_button.call("enable" if toggle else "disable")

func untoggle_all_cards():
    selected_card_node = null
    cards_vbox.get_children().map(
        func(child):
            child.self_modulate = Color.WHITE
            child.get_node("%check_box").set_pressed_no_signal(false)
    )


func setup():
    cards_vbox.get_children().map( func(child): child.reset())
    for index in range(page * 3, page * 3 + 3):
        if index < save_data.size():
            var card_node = cards_vbox.get_child(index - (page * 3))
            card_node.setup(save_data[index]["name"], index)
            card_node.setup_team(save_data[index]["miscrits"])
            card_node.visible = true
    update_arrows()

func _on_add_slots_pressed() -> void :
    save_data.append({"name": "default", "miscrits": []})
    page = int((save_data.size() - 1) / 3)
    untoggle_all_cards()
    toggle_save_load(false)
    setup()

func update_arrows() -> void :
    %up.call("disable" if page == 0 else "enable")
    %down.call("disable" if save_data.size() <= (page * 3 + 3) else "enable")

func _on_load_slot_pressed() -> void :
    if is_instance_valid(selected_card_node):
        team_node.my_team = selected_card_node.available_team
        team_node.update_inactive()
        team_node.update_team()

func _on_save_slot_pressed() -> void :
    if is_instance_valid(selected_card_node):
        save_data[selected_card_node.self_index]["miscrits"] = team_node.my_team.duplicate()
        setup()

func _on_up_pressed() -> void :
    page -= 1
    untoggle_all_cards()
    toggle_save_load(false)
    setup()

func _on_down_pressed() -> void :
    page += 1
    untoggle_all_cards()
    toggle_save_load(false)
    setup()

func check_same():
    var saved_hash = JSON.stringify(Server.Player.teams).md5_text()
    var curr_hash = JSON.stringify(save_data).md5_text()
    return saved_hash == curr_hash


func _on_close_pressed() -> void :
    if check_same():
        super._on_exit_pressed()
        return

    %cards_vbox.visible = false
    %progress.visible = true
    %progres_label.text = "Saving..."
    var res = await Server.rpc_call("set_player_teams", {"teams": save_data})
    if not res["success"]:
        Main.show_popup("There was an error saving your teams")
    else:
        Server.Player.teams = save_data
        super._on_exit_pressed()
