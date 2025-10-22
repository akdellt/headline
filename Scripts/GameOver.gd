extends Control 

@onready var label_razao = $PainelConfig/MarginContainer/ContainerConfig/DescricaoFim
@onready var label_tempo = $PainelConfig/MarginContainer/ContainerConfig/DuracaoCargo
@onready var botao_sair = $PainelConfig/MarginContainer/ContainerConfig/HBoxContainer/BotaoSair

func _ready():
	botao_sair.pressed.connect(_on_botao_sair_pressed)

# Chamado quando o botão "Sair" é pressionado
func _on_botao_sair_pressed():
	# Volta para a cena do menu principal (Verifique o caminho!)
	get_tree().change_scene_to_file("res://SCENES/menu_principal.tscn")
