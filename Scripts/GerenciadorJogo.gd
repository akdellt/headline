extends Node

signal game_over_acionado

# --- ESTADO ATUAL DO JOGO ---
var valores_classes = {
	"FINANCEIRO"	: 3,
	"EQUIPE"		: 3,
	"PRESSAO"		: 3,
	"CREDIBILIDADE"	: 3
}

var valores_pilares = {
	"SAUDE"			: 50,
	"GOVERNO"		: 50,
	"COESAO_SOCIAL"	: 50
}

# Verifica se está no cenário de crise
var cenario_crise = false
var pilar_crise		: NoticiaRecurso.PilarSocial = NoticiaRecurso.PilarSocial.NENHUM
var pilar_critico	: NoticiaRecurso.PilarSocial = NoticiaRecurso.PilarSocial.NENHUM
var contador_noticias_critico: int = 0
var noticias_vistas	: Array = []
var game_is_over: bool = false

# --- CONSTANTES DO JOGO ---
const CRITICO_SAUDE 		= 25
const CRITICO_GOVERNO 		= 25
const CRITICO_SOCIAL 		= 25
const NUM_CARTAS_CRITICO 	= 2 # MUDAR ISSO DEPOIS

const LIMITE_MAX_CLASSE 	= 4
const LIMITE_MIN_CLASSE 	= 1

# --- BANCO DE NOTÍCIAS ---
@export_group("Baralhos")
@export var cartas_noticias: Array[NoticiaRecurso]
@export var cartas_decisoes: Array[DecisaoRecurso]

# --- POOLS DE IMAGENS POR PILAR
@export_group("Banco de Imagens")
@export var imagens_db: Dictionary[NoticiaRecurso.TopicoImagem, Texture2D] = {}

# --- LÓGICA PRINCIPAL ---
func proxima_noticia() -> Resource:
	var noticias_possiveis: Array
	var carta_escolhida: Resource = null
	
	# 1 - MAIOR PRIORIDADE: CARTAS GATILHO
	for classe in valores_classes:
		var limite_atingido = 0 # 0 = neutro, 1 = max, -1 = min
		if valores_classes[classe] >= LIMITE_MAX_CLASSE:
			limite_atingido = 1
		elif valores_classes[classe] <= LIMITE_MIN_CLASSE:
			limite_atingido = -1
		if limite_atingido != 0:
			noticias_possiveis = filtrar_decisoes_limite(classe, (limite_atingido == 1))
			if not noticias_possiveis.is_empty():
				carta_escolhida = noticias_possiveis.pick_random()
				break
	
	# 
	if carta_escolhida == null:
	# 2 - CENÁRIO DE CRISE
		if cenario_crise:
			noticias_possiveis = filtrar_noticias_crise(pilar_crise)
		# 3 - NÍVEL CRÍTICO (ATO INTERMEDIÁRIO)
		elif pilar_critico != NoticiaRecurso.PilarSocial.NENHUM:
			noticias_possiveis = filtrar_noticias_critico(pilar_critico)
		# 4 - SITUAÇÃO NORMAL
		else:
			noticias_possiveis = filtrar_noticias_gerais()

		# Agora, escolhemos uma carta da lista que foi selecionada
		if not noticias_possiveis.is_empty():
			carta_escolhida = noticias_possiveis.pick_random()
		
	# BLOQUEIA CARTAS JÁ MOSTRADAS
	if carta_escolhida != null:
		noticias_vistas.append(carta_escolhida)
		return carta_escolhida
	else:
		return null


# --- FUNÇÕES AUXILIARES ---
func filtrar_noticias_gerais() -> Array[NoticiaRecurso]:
	return cartas_noticias.filter(func(n): 
		return n.tipo_noticia == NoticiaRecurso.TipoDeNoticia.GERAL and \
			not noticias_vistas.has(n)
	)

func filtrar_noticias_crise(pilar: NoticiaRecurso.PilarSocial) -> Array[NoticiaRecurso]:
		return cartas_noticias.filter(func(n):
			# CONDIÇÃO 1: O tipo da notícia TEM QUE SER de crise.
			return n.tipo_noticia == NoticiaRecurso.TipoDeNoticia.CRISE and \
			# CONDIÇÃO 2: E o pilar dela TEM QUE SER o que estamos procurando.
				n.pilar_relacionado == pilar and \
					not noticias_vistas.has(n)
		)

func filtrar_noticias_critico(pilar: NoticiaRecurso.PilarSocial) -> Array[NoticiaRecurso]:
	return cartas_noticias.filter(func(n):
		return n.tipo_noticia == NoticiaRecurso.TipoDeNoticia.CRITICO and \
			n.pilar_relacionado == pilar and \
			not noticias_vistas.has(n)
	)

func filtrar_decisoes_limite(classe_nome: String, maximo: bool) -> Array[DecisaoRecurso]:
	var classe_enum = DecisaoRecurso.ClasseControle.get(classe_nome.to_upper())
	
	return cartas_decisoes.filter(func(d): 
		return d.classe_gatilho == classe_enum and \
			d.gatilho_limite_max == maximo and \
				not noticias_vistas.has(d)
		)
		
# FUNÇÃO DE ESCOLHA
func aplicar_efeitos(efeitos: EfeitosRecurso):
	if efeitos == null: return # Checagem de segurança

	# Aplicar efeitos das classes
	valores_classes["FINANCEIRO"] += efeitos.financeiro
	valores_classes["EQUIPE"] += efeitos.equipe
	valores_classes["PRESSAO"] += efeitos.pressao
	valores_classes["CREDIBILIDADE"] += efeitos.credibilidade

	# Aplicar efeitos dos pilares
	valores_pilares["SAUDE"] += efeitos.saude
	valores_pilares["GOVERNO"] += efeitos.governo
	valores_pilares["COESAO_SOCIAL"] += efeitos.coesao_social
	
	if pilar_critico != NoticiaRecurso.PilarSocial.NENHUM:
		contador_noticias_critico += 1
		print("Carta de aviso %d de %d jogada." % [contador_noticias_critico, NUM_CARTAS_CRITICO])
	
	print("novos valores: ", valores_classes, valores_pilares)
	verificar_mudancas_estado()
	
func verificar_mudancas_estado():
	# LÓGICA DE GAME OVER
	for pilar_nome in valores_pilares:
		if valores_pilares[pilar_nome] <= 0:
			print("GAME OVER - O PILAR DA %s FOI DESTRUÍDO" % pilar_nome)
			game_is_over = true
			emit_signal("game_over_acionado") 
			return
		
	for classe_nome in valores_classes:
		if valores_classes[classe_nome] <= 0 or \
		valores_classes[classe_nome] >= 5:
			print("GAME OVER - A CLASSE %s FOI DESTRUÍDA" % classe_nome)
			game_is_over = true
			emit_signal("game_over_acionado") 
			return
	
	# LÓGICA PARA ENTRAR NA CRISE
	if pilar_critico != NoticiaRecurso.PilarSocial.NENHUM and \
		contador_noticias_critico >= NUM_CARTAS_CRITICO:
			print("INIÍCIO DA CRISE SANITÁRIA")
			cenario_crise = true
			pilar_crise = pilar_critico
			pilar_critico = NoticiaRecurso.PilarSocial.NENHUM
			contador_noticias_critico = 0
			return
			
	# LÓGICA DE SITUAÇÃO CRÍTICA
	if pilar_critico == NoticiaRecurso.PilarSocial.NENHUM and not cenario_crise:
		if valores_pilares["SAUDE"] <= CRITICO_SAUDE:
			print("PILAR DA SAÚDE EM NÍVEL CRÍTICO")
			pilar_critico = NoticiaRecurso.PilarSocial.SAUDE
			contador_noticias_critico = 0
