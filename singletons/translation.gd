extends Node

var en_translation: = load("res://translation/translation.en.translation")

signal locale_changed

func get_not_enough_currency_text(currency: Variant) -> String:

    if not currency:
        return tr("GERRORS_NOT_ENOUGH_CURRENCY")
    else:
        return tr("GERRORS_NOT_ENOUGH_%s" % currency.to_upper())

func get_currency_text(currency: String) -> String:



    return tr("CURRENCY_%s" % currency.to_upper())

func display_currency_amount_tooltip(currency: String, value: int):

    if value == 1:
        return tr("CURRENCY_AMOUNT_TOOLTIP_%s_SINGULAR" % currency.to_upper()) % value
    else:
        return tr("CURRENCY_AMOUNT_TOOLTIP_%s" % currency.to_upper()) % value


func get_miscrit_name(miscrit_name: String):
    var tr_key: String = "M_%s_N" % miscrit_name
    var tr_result: String = tr(tr_key)

    if (tr_key == tr_result) or ( not tr_result):

        return miscrit_name
    return tr_result

func get_relic_name(relic_name: String):
    var relic_name_converted: String = relic_name.replace("'", "").replace(" ", "_").to_upper()
    var tr_key: String = "R_%s_N" % relic_name_converted
    var tr_result: String = tr(tr_key)

    if tr_key == tr_result:

        return relic_name
    return tr_result

func get_potion_name(potion_name: String):
    var potion_name_converted: String = potion_name.replace("'", "").replace(" ", "_").to_upper()
    var tr_key: String = "P_%s_N" % potion_name_converted
    var tr_result: String = tr(tr_key)

    if tr_key == tr_result:

        return potion_name
    return tr_result

func get_ability_name(ability_name: String):
    var ability_name_converted: String = ability_name.replace(" ", "_").replace("-", "").replace("'", "").to_upper()
    var tr_key: String = "A_%s_N" % ability_name_converted
    var tr_result: String = tr(tr_key)

    if tr_key == tr_result:

        return ability_name
    return tr_result

func get_ability_desc(ability_name: String, original_en_desc: String):

    var ability_name_converted: String = ability_name.replace(" ", "_").replace("-", "").replace("'", "").to_upper()
    var tr_key: String = "A_%s_D" % ability_name_converted
    var translated_en_desc: String = en_translation.get_message(tr_key)
    if translated_en_desc != original_en_desc:
        return original_en_desc

    var tr_result: String = tr(tr_key)
    if tr_key == tr_result:

        return original_en_desc
    return tr_result

func get_ability_enchant_desc(ability_name: String, original_en_enchant_desc: String):

    var ability_name_converted: String = ability_name.replace(" ", "_").replace("-", "").replace("'", "").to_upper()
    var tr_key: String = "A_%s_ED" % ability_name_converted
    var translated_en_enchant_desc: String = en_translation.get_message(tr_key)
    if translated_en_enchant_desc != original_en_enchant_desc:
        return original_en_enchant_desc

    var tr_result: String = tr(tr_key)
    if tr_key == tr_result:

        return original_en_enchant_desc
    return tr_result

func get_dialogue_text(npc_name: String, entry_key: String, original_en_text: String):
    npc_name = npc_name.to_lower().replace(" ", "_")
    var tr_key: String = "D_%s_%s" % [npc_name.to_upper(), entry_key.to_upper()]
    var translated_text: String = en_translation.get_message(tr_key)
    if original_en_text != translated_text:
        return original_en_text

    var tr_result: String = tr(tr_key)
    if tr_key == tr_result:
        return original_en_text
    return tr_result

func get_dialogue_choice_text(npc_name: String, entry_key: String, choice_index: int, original_en_text: String):
    npc_name = npc_name.to_lower().replace(" ", "_")
    var tr_key: String = "DC_%s_%s_%d" % [npc_name.to_upper(), entry_key.to_upper(), choice_index]
    var translated_text: String = en_translation.get_message(tr_key)
    if original_en_text != translated_text:
        return original_en_text

    var tr_result: String = tr(tr_key)
    if tr_key == tr_result:
        return original_en_text
    return tr_result

func set_locale(locale: String):
    TranslationServer.set_locale(locale)
    locale_changed.emit()
