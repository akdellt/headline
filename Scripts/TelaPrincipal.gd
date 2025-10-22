extends Control

const PopUpDecisao = preload("res://Scenes/decisao_especial.tscn")
const CitacaoPostCena = preload("res://Scenes/citacao_post.tscn")
const TelaConfigCena = preload("res://Scenes/tela_config.tscn")
const GameOverCena = preload("res://Scenes/tela_game_over.tscn")

@onready var gerenciador_jogo 	= $"GerenciadorJogo"

# BARRAS DE PROGRESSO CLASSES
@onready var financeiro_bar = $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaStatus/Classes/LayoutClasses/GridContainer/BarraFinanceiro
@onready var equipe_bar = $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaStatus/Classes/LayoutClasses/GridContainer/BarraEquipe
@onready var pressao_bar = $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaStatus/Classes/LayoutClasses/GridContainer/BarraPressao
@onready var credibilidade_bar = $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaStatus/Classes/LayoutClasses/GridContainer/BarraCredibilidade

# ELEMENTOS DA NOTÍCIA
@onready var botao_config 		= $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaSite/Header/HBoxContainer/BotaoConfig
@onready var label_manchete 	= $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaSite/Noticia/MarginContainer/LayoutConteudo/Manchete
@onready var label_descricao 	= $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaSite/Noticia/MarginContainer/LayoutConteudo/DescricaoNoticia
@onready var imagem_noticia 	= $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaSite/Noticia/MarginContainer/LayoutConteudo/ImagemNoticia

# BOTÕES DE OPÇÃO
@onready var botao1 = $MarginContainer/LayoutPrincipal/PainelDireito/MesaMargem/Mesa/Botao1
@onready var botao2 = $MarginContainer/LayoutPrincipal/PainelDireito/MesaMargem/Mesa/Botao2
@onready var botao3 = $MarginContainer/LayoutPrincipal/PainelDireito/MesaMargem/Mesa/Botao3

# ELEMENTO DE NOTIFICACAO
@onready var monitor = $MarginContainer/LayoutPrincipal/PainelDireito/Monitor
@onready var feed_container = $MarginContainer/LayoutPrincipal/PainelDireito/Monitor/LayoutMonitor/TelaStatus/Notificacoes/ScrollContainer/FeedContainer
@export var icone_citacao: Texture2D
const MAX_CITACOES = 4

@onready var feedback_timer = $Timer

const BAR_TEXTURES = [
	preload("res://Assets/UI/Barras/classe_barra_0.tres"),
	preload("res://Assets/UI/Barras/classe_barra_1.tres"),
	preload("res://Assets/UI/Barras/classe_barra_2.tres"),
	preload("res://Assets/UI/Barras/classe_barra_3.tres"),
	preload("res://Assets/UI/Barras/classe_barra_4.tres"),
	preload("res://Assets/UI/Barras/classe_barra_5.tres"),
]

# -- VARIÁVEIS DE CONTROLE
var carta_atual: Resource
var painel_config = null

# -- LÓGICA PRINCIPAL DO JOGO
func _ready():
	proxima_noticia()
	botao_config.pressed.connect(_on_botao_config_pressed)
	gerenciador_jogo.game_over_acionado.connect(_on_game_over_acionado)
	
func proxima_noticia():
	# 1 - PEDE PRÓXIMA NOTÍCIA
	var carta: Resource = gerenciador_jogo.proxima_noticia()
	
	# 2 - VERIFICA SE JOGO ACABOU OU NÃO TEM MAIS NOTÍCIAS
	if carta == null:
		print ("FIM DE JOGO ou nenhuma notícia encontrada") # MUDAR PARA APARECER TELA DE FIM DE DEMO
		botao1.disabled = true
		botao2.disabled = true
		botao3.disabled = true
		return
	
	# GUARDA CARTA ATUAL
	carta_atual = carta
	
	# 3 - DECIDE O QUE MOTRAR
	
	if carta is DecisaoRecurso:
		_mostrar_popup_decisao(carta)
	elif carta is NoticiaRecurso:
		#RESETA E ATUALIZA INTERFACE COM NOVOS DADOS
		_atualizar_conteudo_noticia(carta)
		_atualizar_imagem_noticia(carta)
		#_atualizar_estado_botoes() -- função rpa quando colocar cartas especiais
		botao1.disabled = false
		botao2.disabled = false
		botao3.disabled = false

# --- FUNÇÕES AUXILIARES ---
# ATUALIZA TEXTOS
func _atualizar_conteudo_noticia(noticia: NoticiaRecurso):
	label_manchete.text = noticia.titulo
	label_descricao.text = noticia.descricao

# ATUALIZA COMIDA
func _atualizar_imagem_noticia(noticia: NoticiaRecurso):
	var categoria_imagem = noticia.topico_imagem
	var imagem_selecionada: Texture2D = null
	
	if gerenciador_jogo.imagens_db.has(categoria_imagem):
		imagem_selecionada = gerenciador_jogo.imagens_db[categoria_imagem]
	else:
		print("NENHUMA IMAGEM ENCONTRADA NO BANCO DE DADOS")
	imagem_noticia.texture = imagem_selecionada

func _atualizar_display_atributos():
	# Pega os valores atuais do GerenciadorJogo
	var val_fin = gerenciador_jogo.valores_classes["FINANCEIRO"]
	var val_eqp = gerenciador_jogo.valores_classes["EQUIPE"]
	var val_prs = gerenciador_jogo.valores_classes["PRESSAO"]
	var val_crd = gerenciador_jogo.valores_classes["CREDIBILIDADE"]

	# Mapeia os valores para estados (1-5) e define a textura USANDO O MESMO ARRAY
	financeiro_bar.texture = BAR_TEXTURES[_map_value_to_bar_index(val_fin)]
	equipe_bar.texture = BAR_TEXTURES[_map_value_to_bar_index(val_eqp)]
	pressao_bar.texture = BAR_TEXTURES[_map_value_to_bar_index(val_prs)]
	credibilidade_bar.texture = BAR_TEXTURES[_map_value_to_bar_index(val_crd)]

func _map_value_to_bar_index(valor: float) -> int:
	var min_val = gerenciador_jogo.LIMITE_MIN_CLASSE
	var max_val = gerenciador_jogo.LIMITE_MAX_CLASSE
	var range_size = max_val - min_val
	var points_per_state = range_size / 6.0
	var valor_clamped = clamp(valor, min_val, max_val)
	var valor_normalizado = valor_clamped - min_val
	var index = min(5, floor(max(0, valor_normalizado - 0.01) / points_per_state))
	return int(index)

# CRIA E EXIBE POPUP
func _mostrar_popup_decisao(decisao: DecisaoRecurso):
	var popup = PopUpDecisao.instantiate()
	
	monitor.add_child(popup)
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.escolha_feita.connect(_on_decisao_especial_feita)
	popup.popular_dados(decisao)
	
	botao1.disabled = true
	botao2.disabled = true
	botao3.disabled = true
	
func _on_decisao_especial_feita(opcao_escolhida: OpcaoRecurso):
	gerenciador_jogo.aplicar_efeitos(opcao_escolhida.efeitos)
	_atualizar_display_atributos()
	#mostrar_notificacao(opcao_escolhida)
	_iniciar_delay_proxima_noticia()

func mostrar_notificacao(texto_reacao: String):
	if texto_reacao.is_empty():
		return
		
	var nova_citacao =  CitacaoPostCena.instantiate()
	nova_citacao.ready.connect(nova_citacao.set_dados.bind(icone_citacao, texto_reacao))
	
	feed_container.add_child(nova_citacao)
	#feed_container.move_child(nova_citacao, 0)
	
	while feed_container.get_child_count() > MAX_CITACOES:
		var mais_antigo = feed_container.get_child(0)
		feed_container.remove_child(mais_antigo)
		mais_antigo.queue_free()
		
	nova_citacao.modulate.a = 0.0
	var tween = create_tween().set_trans(Tween.TRANS_QUAD)
	tween.tween_property(nova_citacao, "modulate:a", 1.0, 0.5)

func _on_game_over_acionado():
	get_tree().change_scene_to_file("res://Scenes/tela_game_over.tscn")


# --- SINAIS DOS BOTOES ---
func _on_botao_config_pressed():
	# Se a instância do painel de config ainda não existe...
	if not is_instance_valid(painel_config):
		painel_config = TelaConfigCena.instantiate()
		
		# --- MUDANÇA PRINCIPAL AQUI ---
		# Adiciona como filho da própria TelaPrincipal (self), não do Monitor.
		add_child(painel_config)
		
		# Faz o painel ocupar a TELA INTEIRA (do seu pai, a TelaPrincipal).
		painel_config.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		# -----------------------------
		
		# Conecta os sinais da instância (só precisa fazer uma vez)
		painel_config.retornar_pressionado.connect(_on_config_ingame_retornar_pressed)
		painel_config.sair_menu_pressionado.connect(_on_config_ingame_sair_pressed)
	
	# Configura para mostrar o botão "Sair para Menu" e mostra o painel
	painel_config.setup_botoes(true)
	painel_config.show()

func _on_config_ingame_retornar_pressed():
	if is_instance_valid(painel_config):
		painel_config.hide()

func _on_config_ingame_sair_pressed():
	get_tree().change_scene_to_file("res://SCENES/menu_principal.tscn")

func _botao1_pressionado():
	# Garante que a carta atual é uma NoticiaRecurso antes de prosseguir
	if not carta_atual is NoticiaRecurso:
		printerr("Erro: arta atual não é uma NoticiaRecurso")
		return

	var efeitos = carta_atual.efeitos_investigar
	var reacao = carta_atual.reacao_social_investigar

	gerenciador_jogo.aplicar_efeitos(efeitos)
	_atualizar_display_atributos()
	mostrar_notificacao(reacao)
	_iniciar_delay_proxima_noticia()
	
func _botao2_pressionado():
	if not carta_atual is NoticiaRecurso:
		printerr("Erro: carta atual não é uma NoticiaRecurso")
		return

	var efeitos = carta_atual.efeitos_aprovar
	var reacao = carta_atual.reacao_social_aprovar

	gerenciador_jogo.aplicar_efeitos(efeitos)
	_atualizar_display_atributos()
	mostrar_notificacao(reacao)
	_iniciar_delay_proxima_noticia()
	
func _botao3_pressionado():
	if not carta_atual is NoticiaRecurso:
		printerr("carta atual não é uma NoticiaRecurso")
		return

	var efeitos = carta_atual.efeitos_recusar
	var reacao = carta_atual.reacao_social_recusar

	gerenciador_jogo.aplicar_efeitos(efeitos)
	_atualizar_display_atributos()
	mostrar_notificacao(reacao)
	_iniciar_delay_proxima_noticia()


func _iniciar_delay_proxima_noticia():
	# BLOQUEIA CLIQUE DUPLO
	botao1.disabled = true
	botao2.disabled = true
	botao3.disabled = true
	
	# INICIA TIMER
	feedback_timer.start()

func _on_timer_timeout() -> void:
	proxima_noticia()
	
