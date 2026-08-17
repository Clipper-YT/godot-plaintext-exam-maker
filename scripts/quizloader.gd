##Loads a specific folder into [property]Global.quizzes[/property]. Uses [property]Global.Quiz[/property], [property]Global.Question[/property], and [property]Global.Answer[/property].
extends RefCounted
class_name QuizLoader

func _init(subfolder_name:String) -> void:
	# Get folder and its definition
	var folder_definition = FileAccess.open(Global.root_folder_path+subfolder_name+"/DEF.txt", FileAccess.READ)
	var folder = DirAccess.open(Global.root_folder_path+subfolder_name)
	
	# create quiz instance
	var new_quiz = Global.Quiz.new()
	new_quiz.folder_name = subfolder_name
	# get quiz definitions information
	while !folder_definition.eof_reached():
		var line = folder_definition.get_line()
		if line.is_empty() or line.begins_with("#"):
			continue
		var split = line.split("=", false, 1)
		if split.size() != 2:
			continue
		match split[0]:
			"name":
				new_quiz.quiz_name = split[1]
			"description":
				new_quiz.quiz_description = split[1]
			"author":
				new_quiz.quiz_author = split[1]
		
	# setup files to search inside
	var file_list = []
	for i in folder.get_files():
		if i.get_extension() == "txt" && !i.containsn("DEF.txt"):
			file_list.append(i)
	
	# file search
	for i in file_list:
		var file = FileAccess.open(Global.root_folder_path + subfolder_name + "/" + i, FileAccess.READ)
		#print("--Opening File: " + i)
		
		var question = Global.Question.new()
		
		# loop through each file's contents
		var line = file.get_line()
		while !file.eof_reached():
			if line.begins_with("q="):
				if !question.answers.is_empty(): # should only activate on loop
					#print("QUESTION ADDED - ANSWER AMOUNT "+str(question.answers.size()))
					new_quiz.questions.append(question)
				question = Global.Question.new() # reset question
				if line.trim_prefix("q=").begins_with("["):
					question.image_path = line.trim_prefix("q=[img]")
				else:
					question.text = line.trim_prefix("q=")
			else:
				# begin parsing answer lines
				var answer = Global.Answer.new()
				# correct answer marking
				if line.begins_with("!"):
					answer.correct = true
					line = line.trim_prefix("!")
				# true/false autocomplete
				if line.contains("True"):
					answer.text = line
					question.answers.append(answer)
					var false_answer = Global.Answer.new()
					false_answer.text = "False"
					question.answers.append(false_answer)
					#print("QUESTION ADDED - TRUE OR FALSE")
				elif line.contains("False"):
					answer.text = line
					question.answers.append(answer)
					var true_answer = Global.Answer.new()
					true_answer.text = "True"
					question.answers.append(true_answer)
					#print("QUESTION ADDED - TRUE OR FALSE")
				# normal line addition
				elif !line.is_empty():
					if line.begins_with("[img]"):
						answer.image_path = line.trim_prefix("[img]")
					else:
						answer.text = line
					question.answers.append(answer)
			line = file.get_line()
		
		# when eof is reached, make sure that if there is a question it gets added anyway
		if !question.answers.is_empty():
			#print("QUESTION ADDED - ANSWER AMOUNT "+str(question.answers.size()))
			new_quiz.questions.append(question)
		#print("--File Closed: " + i)
	# append the whole quiz into the list of quizzes
	Global.quizzes.append(new_quiz)
	#print("Quiz Set Up Complete: "+subfolder_name+" or "+new_quiz.quiz_name)
