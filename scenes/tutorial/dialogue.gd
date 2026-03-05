extends VBoxContainer

@onready var text_label: Label = $middle / vbox / text_margin / text
@onready var action_buttons: VBoxContainer = $middle / vbox / action_buttons / vbox
@onready var animation_player: AnimationPlayer = $lower / AnimationPlayer
@onready var title: MultiLineLabel = $upper / header / title
@onready var middle = $middle
@onready var lower: TextureRect = $lower

var npc_name: String = ""

var dialogue_data = {
    "step_1":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 63, "y": 22}, 
        "data":
        {
            "0":
            {
                "text": "D_TUTORIAL_STEP_1_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_1_0_0", "data": {"goto": "1"}}]
            }, 
            "1":
            {
                "text": "D_TUTORIAL_STEP_1_1", 
                "choices": [{"text": "DC_TUTORIAL_STEP_1_1_0", "data": {"goto": "2"}}]
            }, 
            "2":
            {
                "text":
                "D_TUTORIAL_STEP_1_2", 
                "choices": [{"text": "DC_TUTORIAL_STEP_1_2_0", "data": {"goto": "exit"}}]
            }
        }
    }, 
    "step_2":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 63, "y": 22}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_2_0", 
                "choices": []
            }, 
        }
    }, 
    "step_3":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 36, "y": 30}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_3_0", 
                "choices": []
            }, 
        }
    }, 
    "step_4":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 36, "y": 40}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_4_0", 
                "choices": []
            }, 
        }
    }, 
    "step_5":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 60}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_5_0", 
                "choices": []
            }, 
        }
    }, 
    "step_6":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 17, "y": 29}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_6_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_6_0_0", "data": {"goto": "exit"}}]
            }, 
        }
    }, 
    "step_7":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 40, "y": 29}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_7_0", 
                "choices": []
            }, 
        }
    }, 
    "step_8":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 38}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_8_0", 
                "choices": []
            }, 
        }
    }, 
    "step_9":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 38}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_9_0", 
                "choices": []
            }, 
        }
    }, 
    "step_10":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 38}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_10_0", 
                "choices": []
            }, 
        }
    }, 
    "step_11":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 38}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_11_0", 
                "choices": []
            }, 
        }
    }, 
    "step_12":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 38}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_12_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_12_0_0", "data": {"goto": "exit"}}]
            }, 
        }
    }, 
    "step_13":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 45}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_13_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_13_0_0", "data": {"goto": "1"}}]
            }, 
            "1":
            {
                "text": "D_TUTORIAL_STEP_13_1", 
                "choices": [{"text": "DC_TUTORIAL_STEP_13_1_0", "data": {"goto": "exit"}}]
            }, 
        }
    }, 
    "step_14":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 45}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_14_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_14_0_0", "data": {"goto": "1"}}]
            }, 
            "1":
            {
                "text":
                "D_TUTORIAL_STEP_14_1", 
                "choices": [{"text": "DC_TUTORIAL_STEP_14_1_0", "data": {"goto": "2"}}]
            }, 
            "2":
            {
                "text":
                "D_TUTORIAL_STEP_14_2", 
                "choices": [{"text": "DC_TUTORIAL_STEP_14_2_0", "data": {"goto": "exit"}}]
            }, 
        }
    }, 
    "step_15":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 22, "y": 45}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_15_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_15_0_0", "data": {"goto": "1"}}]
            }, 
            "1":
            {
                "text":
                "D_TUTORIAL_STEP_15_1", 
                "choices": [{"text": "DC_TUTORIAL_STEP_15_1_0", "data": {"goto": "exit"}}]
            }, 
        }
    }, 
    "step_16":
    {
        "display_name": "Forest Guard", 
        "position": {"x": 63, "y": 22}, 
        "data":
        {
            "0":
            {
                "text":
                "D_TUTORIAL_STEP_16_0", 
                "choices": [{"text": "DC_TUTORIAL_STEP_16_0_0", "data": {"goto": "1"}}]
            }, 
            "1":
            {
                "text":
                "D_TUTORIAL_STEP_16_1", 
                "choices": [{"text": "DC_TUTORIAL_STEP_16_1_0", "data": {"goto": "exit"}}]
            }, 
        }
    }, 
}

var final_scale: float = 1.0

func set_final_scale():
    final_scale = min(1.0 + ((1.0 - Settings.ui_zoom_scale)), 1.45)

func play_enter_animation():
    self.scale = Vector2(final_scale * 0.7, final_scale * 0.7)

    animation_player.play("enter")

    var tween: Tween = create_tween()
    tween.tween_property(self, "scale", Vector2(final_scale * 1.05, final_scale * 1.05), 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
    tween.tween_property(self, "scale", Vector2(final_scale, final_scale), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)

func play_exit_animation():
    self.scale = Vector2(final_scale, final_scale)

    animation_player.play("exit")

    var tween: Tween = create_tween()
    tween.tween_property(self, "scale", Vector2(final_scale * 1.05, final_scale * 1.05), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
    tween.tween_property(self, "scale", Vector2(0.0, 0.0), 0.15).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)

func spawn_continue(npc: String, x = 0, y = 0):
    set_final_scale()
    npc_name = npc
    var data: Dictionary = dialogue_data[npc]
    title.text = data["display_name"]
    title.update()
    var pos_x = data["position"]["x"]
    var pos_y = data["position"]["y"]
    pos_x = x if x != 0 else pos_x
    pos_y = y if y != 0 else pos_y

    pos_x = get_viewport().get_visible_rect().size.x / 100 * pos_x
    pos_y = get_viewport().get_visible_rect().size.y / 100 * pos_y

    self.position = Vector2(pos_x, pos_y)
    play_enter_animation()
    await animation_player.animation_finished
    await get_tree().create_timer(0.2).timeout
    play(npc, "0")


func play(npc: String, id: String) -> void :
    var data: Dictionary = dialogue_data[npc]["data"][id]
    var text = tr(data["text"])
    var choices: Array = data["choices"]
    await get_tree().process_frame
    var resize = await get_text_size(text, choices)
    animate(resize)
    Main.children_clear(action_buttons)

    text_label.text = text.replace("{username}", Server.Player.username)
    if animation_player.is_playing():
        await animation_player.animation_finished
    animation_player.play("play")
    await animation_player.animation_finished

    for button_data in choices:
        var button_node = load("res://scenes/npc_dialogue/action_button.tscn").instantiate()
        button_node.text = tr(button_data["text"])
        action_buttons.add_child(button_node)
        button_node.animation_player.play("appear")
        button_node.pressed.connect(button_node_pressed.bind(button_data["data"]))
        await button_node.animation_player.animation_finished


func animate(resize):
    var tween = create_tween()
    tween.tween_property(middle, "size:y", resize, 0.6).set_trans(Tween.TRANS_CUBIC)


func _on_middle_resized() -> void :
    if is_instance_valid(lower):
        lower.position.y = middle.size.y + 20


func get_text_size(text: String, choices: Array):
    var buttons = %test_buttons
    var text_node = %test_text
    Main.children_clear(buttons)
    text_node.text = text.replace("{username}", Server.Player.username)
    for button_data in choices:
        var button_node = load("res://scenes/npc_dialogue/action_button.tscn").instantiate()
        button_node.text = tr(button_data["text"])
        buttons.add_child(button_node)
    await get_tree().create_timer(0.05).timeout
    if choices.is_empty():
        return %middle_size_tester.size.y - 27
    else:
        return %middle_size_tester.size.y


func button_node_pressed(data: Dictionary):
    if "goto" in data:
        var goto: String = data["goto"]
        if goto.is_valid_int():
            play(npc_name, goto)
        elif goto == "exit":
            get_parent().get_parent().finish_step()
        elif goto is String:
            var _func = get(data["goto"])
            if _func and _func is Callable:
                _func.call()
        else:
            printerr("something went wrong - %s " % [data])


func exit():
    if animation_player.is_playing():
        await animation_player.animation_finished
    play_exit_animation()
    await animation_player.animation_finished
    self.queue_free()
