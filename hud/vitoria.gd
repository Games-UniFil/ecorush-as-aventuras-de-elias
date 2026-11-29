extends Control


func _ready() -> void:
	HUD.resetar_estado_novo_jogo()
	HUD.set_process_unhandled_input(false)
	%Menu.grab_focus()


func _exit_tree() -> void:
	HUD.set_process_unhandled_input(true)


func _voltar_ao_menu() -> void:
	get_tree().change_scene_to_file("res://menu_main.tscn")
