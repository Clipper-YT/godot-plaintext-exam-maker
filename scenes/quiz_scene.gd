extends Control

const ANSWER_CONTAINER_INST = preload("res://scenes/quiz_elements/answer_container.tscn")

var questions_list = []
var current_question:int = 0
var last_question:bool = false

var correct_questions = []
var current_answers = []
var correct_answer:int

var selected_answer:int = -1

var answer_list = []

func _ready() -> void:
	questions_list = Global.selected_quiz.questions.duplicate()
	load_current_question()

func load_current_question():
	var question:Global.Question = questions_list[current_question]
	if !question.image_path.is_empty():
		pass # no image support added yet for questions
	$MarginContainer/VBoxContainer/QuestionText.text = question.text
	var answer_index:int = 0
	for i in %AnswerBox.get_children():
		i.queue_free()
	current_answers = []
	answer_list = []
	for answer in question.answers:
		var answer_container = ANSWER_CONTAINER_INST.instantiate()
		if !answer.image_path.is_empty():
			var full_image_path = Global.root_folder_path\
				+ Global.selected_quiz.folder_name\
				+ answer.image_path
			if FileAccess.file_exists(full_image_path):
				answer_container._init_image(load(full_image_path))
		else:
			answer_container._init_text(answer.text)
		answer_container.answer_selected.connect(set_selected_answer.bind(answer_index))
		current_answers.append(answer)
		answer_list.append(answer_container)
		if answer.correct:
			correct_answer = answer_index
		answer_index += 1
		%AnswerBox.add_child(answer_container)

func advance_question():
	if current_question <= questions_list.size() - 1:
		compare_answers()
		if current_question == questions_list.size() - 1:
			last_question = true
		load_current_question()
		set_selected_answer(-1)

func compare_answers():
	if correct_answer == selected_answer:
		correct_questions.append(true)
	else:
		correct_questions.append(false)
	current_question += 1

func set_selected_answer(selection:int):
	for i in (current_answers.size() - 1):
		if i != selection:
			answer_list[i].deselect()
	selected_answer = selection
	if selection == -1:
		%Button.disabled = true
		%Button.text = "No Answer Selected"
	else:
		%Button.disabled = false
		%Button.text = "See Results" if last_question else "Next Question"

func button_pressed() -> void:
	if last_question:
		compare_answers()
		Global.last_quiz_results = correct_questions.duplicate()
		var int_correct:float = 0.0
		var int_total:float = float(questions_list.size())
		for i in correct_questions:
			if i:
				int_correct += 1.0
		print("Quiz Percentages:\nCorrect: "\
		+str(int_correct) + "\nTotal: "+str(int_total)\
		+"\nPercentage: "+str(floori((int_correct/int_total)*100)))
	else:
		advance_question()
