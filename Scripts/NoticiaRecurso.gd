class_name NoticiaRecurso
extends Resource

# --- CATEGORIAS
enum TipoDeNoticia 	{GERAL, CRITICO, CRISE}
enum PilarSocial 	{NENHUM, SAUDE, GOVERNO, COESAO_SOCIAL}
enum TopicoImagem 	{NENHUM, SAUDE_CLINICO, SAUDE_BEM_ESTAR, GOVERNO_PREDIOS, GOVERNO_DOCUMENTOS, SOCIAL_PROTESTO, SOCIAL_MEDO}


# --- DADOS DA NOTICIA ---
@export_group("Dados da Notícia")
@export var titulo: String
@export_multiline var descricao: String
@export var topico_imagem: TopicoImagem = TopicoImagem.NENHUM
@export var tipo_noticia: TipoDeNoticia = TipoDeNoticia.GERAL
@export var pilar_relacionado: PilarSocial = PilarSocial.NENHUM


@export_group("INVESTIGAR")
@export var efeitos_investigar: EfeitosRecurso
@export_multiline var reacao_social_investigar: String

@export_group("APROVAR") 
@export var efeitos_aprovar: EfeitosRecurso
@export_multiline var reacao_social_aprovar: String

@export_group("RECUSAR") 
@export var efeitos_recusar: EfeitosRecurso
@export_multiline var reacao_social_recusar: String
