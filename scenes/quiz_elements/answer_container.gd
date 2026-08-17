extends HBoxContainer
class_name AnswerContainer

signal answer_selected

var image_texture:Texture
var answer_text:String = "Placeholder Text!"
var selected:bool = false

func _init_text(text:String):
	answer_text = text
	$AnswerText.text = answer_text
	$Button.text = "(  )"
	$Image.hide()

func _init_image(image:Texture):
	image_texture = image
	$Image.texture = image_texture
	$Button.text = "(  )"
	$AnswerText.hide()

func deselect():
	$Button.text = "(  )"
	selected = false

func button_pressed():
	$Button.text = "(x)"
	selected = true
	emit_signal("answer_selected")
