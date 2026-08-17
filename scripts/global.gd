extends Node

signal quizzes_loaded

var root_folder_path:String = "res://quizzes/"  # default, will be a user-selected folder
var config_file:ConfigFile = ConfigFile.new()
var quizzes:Array[Quiz] = []

var selected_quiz:Quiz = null
var last_quiz_results = []

class Answer:
	var text:String = ""
	var image_path:String
	var correct:bool = false

class Question:
	var text:String = ""
	var image_path:String
	var answers:Array[Answer] = []

class Quiz:
	var quiz_name:String = ""
	var quiz_description:String = ""
	var quiz_author:String = ""
	var folder_name:String = ""
	var questions:Array[Question] = []

func _ready() -> void:
	if FileAccess.file_exists("user://config.ini"):
		var cfg = config_file.load("user://config.ini")
		if cfg != OK:
			return
		for i in config_file.get_sections():
			root_folder_path = config_file.get_value("path","filepath")
	quiz_setup()

func quiz_setup() -> void:
	#print("SETTING UP QUIZZES!")
	var quizzes_folder = DirAccess.open(root_folder_path)
	for folder_name in quizzes_folder.get_directories():
		var def_path = root_folder_path + folder_name + "/DEF.txt"
		if FileAccess.file_exists(def_path):
			#print("\nSetting Up Quiz: "+folder_name+"\n")
			QuizLoader.new(folder_name)
	
	#var quiz_names:String = ""
	#for i in quizzes:
	#	quiz_names += "\n- "+i.quiz_name
	#print("\nQuizzes Set Up! Quizzes are:"+quiz_names)
	emit_signal("quizzes_loaded")
