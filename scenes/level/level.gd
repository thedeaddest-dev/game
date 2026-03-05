extends PopupMain
class_name Level

@onready var appearance: Appearance = %appearance
@onready var avatar: Avatar = %avatar
@onready var panels = [ %checklist, %appearance, %rank, %traits]
@onready var tabs = %tabs

const tab_config = {
    "traits": {"name": "ULEVEL_TRAITS_HEADER", "animation": {"appear": 188.0, "hide": 44}}, 
    "appearance": {"name": "ULEVEL_APPEARANCE_HEADER", "animation": {"appear": 220.0, "hide": 44}}, 
    "rank": {"name": "ULEVEL_APPEARANCE_PLAYER_RANK_HEADER", "animation": {"appear": 167.0, "hide": 44}}, 
    "checklist": {"name": "ULEVEL_CHECKLIST_HEADER", "animation": {"appear": 165.0, "hide": 44}}
}
var previous_tab: String = ""


func _ready() -> void :
    super._ready()
    for tab in %tabs.get_children():
        tab.pressed.connect(_on_tab_change.bind(tab.name))
    _on_tab_change("traits")
    %checklist.setup()


func enable_tutorial():
    for i in range(4):
        tabs.get_child(i).visible = i == 1
    _on_tab_change("appearance", true)
    avatar.enable_tutorial()
    avatar.on_save_pressed.connect( func(): on_close())


func _on_tab_change(tab_name: String, ignore_animation: bool = false):
    if tab_name == previous_tab:
        return

    %title_text.text = tr(tab_config[tab_name]["name"])
    avatar.on_tab_change(tab_name)

    for panel in panels:
        if panel.name == previous_tab:
            %popup.move_child(panel, 3)
            if !ignore_animation:
                UiTweenAnimator.animate_property(
                    panel, "position:x", tab_config[panel.name]["animation"]["hide"], 0.14
                )
                await get_tree().create_timer(0.05).timeout
            ignore_await_hide(panel, 0.03)

        elif panel.name == tab_name:
            panel.visible = true
            if !ignore_animation:
                UiTweenAnimator.animate_property(
                    panel, "position:x", tab_config[panel.name]["animation"]["appear"], 0.14
                )

    for tab in tabs.get_children():
        tab.selected = tab.name == tab_name
        tab.toggle()

    previous_tab = tab_name


func ignore_await_hide(panel, time):
    await get_tree().create_timer(time).timeout
    panel.visible = false


func _on_avatar_on_gender_pressed(gender: String) -> void :
    appearance.page = 0
    appearance.config["gender"] = gender
    appearance.setup()


func _on_appearance_on_avatar_updated(type: String, variant: Variant) -> void :
    avatar._on_change(type, variant)


func _on_avatar_on_randomized(config: Dictionary) -> void :
    appearance.setup(config)


func on_close():
    Ui.finish_tutorial_step()
    super._on_exit_pressed()


func _on_rank_view_breakdown() -> void :
    _on_tab_change("checklist")
