extends Control

func _ready() -> void:
	# Nasconde il tasto Esci su iOS (policy Apple)
	if OS.get_name() == "iOS":
		$CenterContainer/VBoxContainer/ButtonExit.visible = false

func _on_button_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_button_exit_pressed() -> void:
	get_tree().quit()
