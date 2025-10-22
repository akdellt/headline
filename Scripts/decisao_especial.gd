extends Control

# SINAL DA CENA PARA TELA PRINCIPAL
signal escolha_feita(opcao_escolhida: OpcaoRecurso)

var decisao_atual: DecisaoRecurso
var indice_opcao_selecionada: int = -1

# NÓS DO REMETENTE
@onready var assunto_email = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerConteudo/InfoAssunto/AssuntoEmail
@onready var tag_email = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerConteudo/InfoAssunto/TagEmail
@onready var nome_remetente = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerConteudo/NomeRemetente
@onready var corpo_email = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerConteudo/CorpoEmail

# NÓS DE INTERAÇÃO
@onready var botao_responder = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerConteudo/BotaoResponder
@onready var aba_resposta = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerResposta

# NÓS DA ABA RESPOSTA
@onready var corpo_resposta = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerResposta/AbaResposta/RespostasOpcoes/MarginContainer/VBoxContainer/RichTextLabel
@onready var bloco_respostas = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerResposta/AbaResposta/RespostasOpcoes/MarginContainer/VBoxContainer/BlocoRespostas
@onready var resposta_1 = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerResposta/AbaResposta/RespostasOpcoes/MarginContainer/VBoxContainer/BlocoRespostas/BotaoResposta1
@onready var resposta_2 = $PainelEmail/VBoxContainer/MarginContainer/VBoxContainer/ContainerResposta/AbaResposta/RespostasOpcoes/MarginContainer/VBoxContainer/BlocoRespostas/BotaoResposta2

@onready var feedback_timer = $Timer


# FUNÇÕES
func _ready():
	aba_resposta.hide()
	
	botao_responder.pressed.connect(_on_botao_responder_pressed)
	resposta_1.pressed.connect(_on_opcao_final_pressed.bind(0))
	resposta_2.pressed.connect(_on_opcao_final_pressed.bind(1))

func popular_dados(decisao: DecisaoRecurso):
	decisao_atual = decisao
	
	assunto_email.text = decisao.titulo
	tag_email.text = str(DecisaoRecurso.TagDecisao.keys()[decisao.tag_email]).capitalize()
	nome_remetente.text = decisao.nome_remetente
	corpo_email.text = decisao.email_remetente

func _on_botao_responder_pressed():
	botao_responder.hide()
	
	resposta_1.text = decisao_atual.opcoes[0].texto_opcao
	resposta_2.text = decisao_atual.opcoes[1].texto_opcao
	
	aba_resposta.show()
	
func _on_opcao_final_pressed(index_opcao: int):
	indice_opcao_selecionada = index_opcao
	
	var prompt_confirmacao = decisao_atual.opcoes[index_opcao].texto_prompt_confirmacao
	corpo_resposta.text = prompt_confirmacao
	
	bloco_respostas.hide()
	feedback_timer.start()

func _on_timer_timeout():
	var opcao_escolhida: OpcaoRecurso = decisao_atual.opcoes[indice_opcao_selecionada]
	emit_signal("escolha_feita", opcao_escolhida)
	queue_free()
