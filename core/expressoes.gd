class_name Expressoes
extends RefCounted
## Rosto temporário. Não é atributo novo e não entra no save.
## Os limiares reutilizam energia, estresse e humor que o jogo já calcula.

const VISUAIS: Array[String] = [
	"neutro", "feliz", "cansado", "irritado", "confuso",
	"entediado", "sarcastico", "desesperado", "concentrado",
]
## Humor alto o bastante para parecer satisfação. O padrão da partida fica abaixo disso.
const HUMOR_ALTO := 85

const ALIAS := {
	"estressado": "irritado",
	"falsa_felicidade": "feliz",
	"motivado": "feliz",
	"triste": "cansado",
	"sonolento": "cansado",
	"surpreso": "confuso",
	"constrangido": "confuso",
	"frustrado": "irritado",
}

const EVENTOS := {
	"acordou_cansado": "cansado",
	"alerta_saude": "cansado",
	"contratado": "feliz",
	"entrevista_aprovada": "feliz",
	"teste_aprovado": "feliz",
	"salario_recebido": "feliz",
	"proposta_recusada": "irritado",
	"aluguel_cobrado": "irritado",
	"conta_vencendo": "irritado",
	"proposta_expirada": "cansado",
	"entrevista_reprovada": "desesperado",
	"teste_reprovado": "desesperado",
	"aviso_demissao": "desesperado",
	"demitido": "desesperado",
	"aviso_falencia": "desesperado",
	"motorista_cancelou": "confuso",
}


static func para_visual(id: String) -> String:
	if id in VISUAIS:
		return id
	return str(ALIAS.get(id, "neutro"))


## Cansaço e estresse vencem o contexto, para o rosto não trocar a cada minuto calmo.
static func do_estado(energia: int, estresse: int, humor: int, contexto: String = "") -> String:
	if energia < ProcessoSeletivo.ENERGIA_CANSADO:
		return "cansado"
	if estresse >= Consequencias.ESTRESSE_BURNOUT:
		return "desesperado"
	if estresse >= Consequencias.ESTRESSE_ALERTA:
		return "irritado"
	match contexto:
		"programando":
			return "concentrado"
		"reuniao":
			return "entediado"
		"cobranca":
			return "confuso"
		"inesperado":
			return "confuso"
		_:
			if humor >= HUMOR_ALTO:
				return "feliz"
			return "neutro"


static func contexto_da_fase(fase: String) -> String:
	match fase:
		"desafio":
			return "programando"
		"daily":
			return "reuniao"
		"justificativa":
			return "cobranca"
		"interrupcao", "onboarding":
			return "inesperado"
		_:
			return ""


static func do_jogador(s: GameState) -> String:
	var fase := str(s.trabalho.get("jornada", {}).get("fase", ""))
	return do_estado(s.energia, s.estresse, s.humor, contexto_da_fase(fase))


## Gestor e dev não dividem o mesmo rosto no mesmo momento.
static func do_npc(momento: String, gestor: bool, personalidade: String = "") -> String:
	match momento:
		"reuniao":
			return "feliz" if gestor else "entediado"
		"cobranca":
			return "irritado" if gestor else "cansado"
		"inesperado":
			return "sarcastico" if gestor else "confuso"
		"programando":
			return "concentrado"
		_:
			if personalidade != "":
				return para_visual(personalidade)
			return "neutro"


static func do_cargo(cargo: String) -> String:
	match cargo:
		"Gerente de Projetos", "RH":
			return "feliz"
		"Tech Lead":
			return "sarcastico"
		"Head de Engenharia":
			return "irritado"
		"Coordenador":
			return "entediado"
		_:
			return "neutro"


static func do_evento(nome: String) -> String:
	return str(EVENTOS.get(nome, ""))


static func do_fim(tipo: String) -> String:
	match tipo:
		"aposentadoria":
			return "feliz"
		"burnout":
			return "cansado"
		"falencia", "avc":
			return "desesperado"
		_:
			return "cansado"


## Reação curta de um diálogo que já existe. Vazio não troca o rosto.
static func da_fala(acao: String, valor: int, resultado: String = "") -> Dictionary:
	if acao == "daily" and valor == 2:
		return {"jogador": "sarcastico", "npc": "entediado"}
	if acao == "interrupcao" and valor == 2:
		return {"jogador": "sarcastico", "npc": "irritado"}
	if acao == "justificar" and valor == 2:
		return {"jogador": "sarcastico", "npc": "irritado"}
	if acao == "onboarding" and valor == 1:
		return {"jogador": "sarcastico", "npc": "sarcastico"}
	if acao == "onboarding" and valor == 0:
		return {"jogador": "concentrado", "npc": ""}
	if acao == "responder" and resultado == "erro":
		return {"jogador": "desesperado", "npc": ""}
	if acao == "responder" and resultado == "parcial":
		return {"jogador": "irritado", "npc": ""}
	if acao == "responder" and resultado == "certo":
		return {"jogador": "concentrado", "npc": ""}
	return {"jogador": "", "npc": ""}


static func resultado_do_aviso(aviso: String) -> String:
	if aviso.begins_with("Boa!"):
		return "certo"
	if aviso.begins_with("Funciona, mas"):
		return "parcial"
	if aviso.begins_with("Retrabalho") or aviso.begins_with("Tempo esgotado"):
		return "erro"
	return ""
