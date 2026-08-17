extends Control

func _ready() -> void:
	print("Running quiz loader")
	for i in Global.quizzes:
		var quiz_button = Button.new()
		quiz_button.text = i.quiz_name
		quiz_button.connect("pressed", set_chosen_quiz.bind(i))
		quiz_button.add_theme_font_size_override("font_size", 24)
		$MarginContainer/VBoxContainer.add_child(quiz_button)

func set_chosen_quiz(quiz:Global.Quiz):
	Global.selected_quiz = quiz
	get_tree().change_scene_to_file("res://scenes/quiz_scene.tscn")
