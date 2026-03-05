@tool
class_name MultiLineLabel
extends Label

@export var min_font_size: = 8
@export var max_font_size: = 14
@export var max_width: int
@export var max_height: int
@export var max_lines: int = 2
@export var curr_alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER


func get_text_paragraph() -> TextParagraph:
    var line: = TextParagraph.new()
    line.justification_flags = TextServer.JUSTIFICATION_NONE
    line.alignment = curr_alignment

    return line


func update() -> void :
    var font: = get_theme_font("font")

    var paragraph: = get_text_paragraph()
    paragraph.width = max_width
    paragraph.break_flags = TextServer.BREAK_WORD_BOUND | TextServer.BREAK_MANDATORY

    var curr = max_font_size
    while curr >= min_font_size:
        paragraph.clear()

        if !paragraph.add_string(text, font, curr):
            push_warning("Could not create a string!")
            return

        var y: float = paragraph.get_size().y
        var x: float = paragraph.get_size().x

        if x <= max_width and y <= max_height and paragraph.get_line_count() <= max_lines:
            break

        curr -= 1
    add_theme_font_size_override("font_size", curr)
