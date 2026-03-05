extends PopupMain
class_name UserSettings

func _ready():
    super._ready()
    var date = Time.get_datetime_dict_from_system()
    %info.text = tr("UABOUT_INFO") % [Server.version, date["year"]]
    %time.text = "Server Time: %s" % get_server_time()
    for tab in %tabs.get_children():
        tab.pressed.connect(_on_tab_pressed.bind(tab.name))
        tab.setup()

func get_server_time() -> String:
    var utc_time = Time.get_datetime_dict_from_system(true)

    var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    var months = ["January", "February", "March", "April", "May", "June", 
                  "July", "August", "September", "October", "November", "December"]

    var day_name = days[utc_time.weekday]
    var month_name = months[utc_time.month - 1]
    var day_num = utc_time.day
    var year = utc_time.year
    var hour = utc_time.hour
    var minute = utc_time.minute

    return "%s, %s %d %d, %02d:%02d" % [day_name, month_name, day_num, year, hour, minute]

func toggle_panes():
    for pane in %panes.get_children():
        pane.visible = false

func toggle_tabs(tab: String):
    for node in %tabs.get_children():
        node.selected = tab == node.name
        node.setup()

func _on_tab_pressed(tab: String):
    if tab != "logout":
        toggle_tabs(tab)
        toggle_panes()
    match tab:
        "profile":
            %ProfileSettings.visible = true
        "account":
            %AccountSettings.visible = true
        "display":
            %DisplaySettings.visible = true
        "sound":
            %SoundSettings.visible = true
        "community":
            %Community.visible = true
        "logout":
            Main.show_popup(tr("ULOGOUT_POPUP_ARE_YOU_SURE"), tr("ULOGOUT_POPUP_HEADER"), tr("GYES"), true, null, _logout)

func _logout():
    Server.close_connection_and_logout()
    super._on_exit_pressed()

func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_discord_pressed() -> void :
    OS.shell_open("https://discord.gg/miscritsback")

func _on_yt_pressed() -> void :
    OS.shell_open("https://youtube.com/@miscrits_official")


func _on_wom_pressed() -> void :
    OS.shell_open("https://worldofmiscrits.com")
