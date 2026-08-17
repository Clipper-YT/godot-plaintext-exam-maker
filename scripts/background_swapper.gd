extends Node2D
class_name BackgroundSwapper

var backgrounds:Array = []
var out_of_use_backgrounds:Array = []
var current_background:CanvasItem
var old_background:CanvasItem

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	for bg in get_children():
		backgrounds.append(bg)
		bg.show()
		bg.modulate.a = 0.0
	out_of_use_backgrounds = backgrounds.duplicate()
	_choose_new_background()

func _choose_new_background():
	var background_selection = out_of_use_backgrounds.pick_random()
	old_background = current_background
	current_background = background_selection
	if old_background: get_tree().create_tween().tween_property(old_background, "modulate:a", 0.0, 2.5)
	get_tree().create_tween().tween_property(current_background, "modulate:a", 1.0, 2.5)
	out_of_use_backgrounds = []
	for i in backgrounds:
		i.show()
		if i != old_background && i != current_background:
			out_of_use_backgrounds.append(i)
	await get_tree().create_timer(randf_range(15.0,65.0)).timeout
	_choose_new_background()
