extends Control

signal retornar_pressionado
signal sair_menu_pressionado
# ADD SINAIS PARA OUTRAS OPÇÕES - VOLUME ETC

@onready var botao_retornar = $PainelConfig/MarginContainer/ContainerConfig/HBoxContainer/BotaoRetornar
@onready var botao_sair_menu = $PainelConfig/MarginContainer/ContainerConfig/HBoxContainer/BotaoSair
# ADD REF DAS OUTRAS OPÇÕES

func _ready():
	botao_retornar.pressed.connect(_on_botao_retornar_pressed)
	botao_sair_menu.pressed.connect(_on_botao_sair_menu_pressed)
	# CONECTAR SLIDERS E OUTRAS OPCOES
	
func setup_botoes(mostrar_sair_menu: bool):
	botao_sair_menu.visible = mostrar_sair_menu
	
func _on_botao_retornar_pressed():
	emit_signal("retornar_pressionado")

func _on_botao_sair_menu_pressed():
	emit_signal("sair_menu_pressionado")
	
# FUNÇÕES DE CONTROLE
