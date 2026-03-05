extends Label
class_name RatingLabel

func setup(miscrit: PlayerMiscrit):
    var rating = miscrit.get_rating()
    var rating_color = Utils.get_rating_color(rating)
    %rating.text = rating.replace("+", "").replace("-", "")
    %rating.add_theme_color_override("font_color", rating_color)
    %rating.add_theme_color_override("font_outline_color", rating_color.darkened(0.7))
    %sign.add_theme_color_override("font_color", rating_color)
    %sign.add_theme_color_override("font_outline_color", rating_color.darkened(0.7))
    var fontsize = %rating.get_theme_font_size("font_size")
    %sign.add_theme_font_size_override("font_size", fontsize - 3)
    if fontsize != 12:
        %sign.position.y += 3
    if "+" in rating:
        %sign.visible = true
        %sign.text = "+"
    elif "-" in rating:
        %sign.visible = true
        %sign.text = "-"
    else:
        %sign.visible = false
