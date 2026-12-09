class_name ProgressionNoticeSkin
extends Control
## Окно «Новое достижение» в стиле кита (UI-1). Узлы и пути использует graybox_vertical_slice.gd:
## Center/Card/Margin/Box/(Title, Scroll/TextMargin/Message, ConfirmButton).

@onready var scroll: ScrollContainer = $Center/Card/Margin/Box/Scroll


func _ready() -> void:
	UiScrollStyle.apply(scroll.get_v_scroll_bar())
