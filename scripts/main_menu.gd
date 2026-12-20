extends Control

func _ready() -> void:
	# Nasconde il tasto Esci su iOS (policy Apple)
	if OS.get_name() == "iOS":
		$CenterContainer/VBoxContainer/ButtonExit.visible = false
	
	# Mostra il banner pubblicitario nella schermata iniziale
	AdManager.show_banner()

func _on_button_game_pressed() -> void:
	# Nasconde il banner durante la partita per non intralciare il dito sul paddle
	AdManager.hide_banner()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_button_exit_pressed() -> void:
	get_tree().quit()
