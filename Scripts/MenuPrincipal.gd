extends Control

@onready var tela_configuracoes = $TelaConfig

func _ready():
	tela_configuracoes.retornar_pressionado.connect(_on_config_retornar_pressed)


func _on_botao_iniciar_pressed() -> void:
	var erro = get_tree().change_scene_to_file("res://SCENES/tela_principal.tscn")
	if erro != OK:
		printerr("Erro ao carregar cena principal: ", erro)

func _on_botao_config_pressed() -> void:
	print("Botão de configurações acionado")
	tela_configuracoes.setup_botoes(false)
	tela_configuracoes.show()

func _on_botao_sair_pressed() -> void:
	get_tree().quit()


func _on_config_retornar_pressed() -> void:
	tela_configuracoes.hide()
