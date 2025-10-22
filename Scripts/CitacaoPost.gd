# Em citacao_post.gd
extends PanelContainer

@onready var icon_post = $MarginContainer/Postagem/Icon
@onready var texto_post = $MarginContainer/Postagem/Mensagem

func set_dados(icon: Texture2D, texto: String):	
	# Adiciona checagens extras ANTES de tentar usar as variáveis
	if not is_instance_valid(icon_post):
		printerr("!!! ERRO em set_dados: icon_post é inválido ou null ANTES de usar!!!")
		return
	if not is_instance_valid(texto_post):
		printerr("!!! ERRO em set_dados: texto_post é inválido ou null ANTES de usar!!!")
		return
		
	# Só tenta atribuir se as variáveis forem válidas
	icon_post.texture = icon
	texto_post.text = texto
