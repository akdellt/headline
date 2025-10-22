class_name DecisaoRecurso
extends Resource

# CATEGORIAS
enum ClasseControle {NENHUM, FINANCEIRO, EQUIPE, PRESSAO, CREDIBILIDADE}
enum TagDecisao {INTERNO, EQUIPE, FINANCEIRO, PRESSAO, CREDIBILIDADE}

# DADOS DA DECISAO
@export_group("Dados do Email")
@export var titulo: String
@export var tag_email: TagDecisao = TagDecisao.INTERNO
@export var nome_remetente: String
@export_multiline var email_remetente: String

# --- OPÇÕES DE DECISÃO ---
# Mantemos o Array aqui para flexibilidade, já que as decisões podem variar mais.
@export_group("Opções de Resposta")
@export var opcoes: Array[OpcaoRecurso]

# CONDIÇÕES DE GATILHO
@export_group("Condições e Gatilhos")
@export var classe_gatilho: ClasseControle = ClasseControle.NENHUM
@export var gatilho_limite_max: bool = true		# false = minimo
