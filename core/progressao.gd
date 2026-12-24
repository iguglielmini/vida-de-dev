class_name Progressao
extends RefCounted
## Progressão RPG (ADR 0015): nível geral, XP e oito atributos de build de 1 a 100.
## Única fonte de concessão de XP e de alocação de pontos. A interface só lê e pede.
##
## Vive em GameState.progressao, separado de s.stacks (0 a 5, conhecimento de stack legado,
## que continua com todos os consumidores atuais) e dos medidores s.humor e s.energia.
## Humor e Energia daqui são atributos permanentes; não mexem nos medidores até haver
## efeito aprovado. Nada aqui muda entrevista, teste técnico, vagas ou economia.
##
## Invariantes:
## - Ponto atribuído é permanente: não existe desatribuir, reset, reembolso ou respec.
## - Cada alocação tem um ID de operação estável ("op-N", sequencial). Só a próxima é aceita:
##   repetir a mesma (duplo toque, replay, reabrir) não debita de novo.
## - XP é creditado uma vez por ID de evento. Nada credita XP ao abrir tela ou carregar.
## - O orçamento da origem é dado uma vez, na partida nova. Save antigo não recebe.

const HARD := ["front", "back", "devops", "ia", "qa"]
const PESSOAIS := ["carisma", "humor", "energia"]
const TODOS := ["front", "back", "devops", "ia", "qa", "carisma", "humor", "energia"]
const NOMES := {
	"front": "Front-end", "back": "Back-end", "devops": "DevOps", "ia": "IA", "qa": "QA",
	"carisma": "Carisma", "humor": "Humor", "energia": "Energia",
}
const POOL_TECNICOS := "tecnicos"
const POOL_LIVRES := "livres"
## [nível inicial, pontos livres da origem]. Faculdade confirmada; Bootcamp e Autodidata
## seguem a proposta aprovada no lote Evolução V1.
const ORIGENS := {"faculdade": [5, 10], "bootcamp": [2, 4], "autodidata": [1, 4]}
const MIN_ATRIBUTO := 1
const MAX_ATRIBUTO := 100
const MAX_LEVEL := 100
const XP_POR_LEVEL := 100
const FATOR_LIMIAR := 50 # 50 × L × (L − 1): soma de 100 × n para n de 1 a L − 1
const PONTOS_TECNICOS_POR_LEVEL := 1
const PONTOS_LIVRES_POR_LEVEL := 1


## XP acumulado para chegar ao nível L: 50 × L × (L − 1). Nível 100 = 495.000.
static func xp_limiar(nivel: int) -> int:
	var l := clampi(nivel, 1, MAX_LEVEL)
	return FATOR_LIMIAR * l * (l - 1)


static func xp_maximo() -> int:
	return xp_limiar(MAX_LEVEL)


static func nivel_por_xp(xp: int) -> int:
	var nivel := 1
	while nivel < MAX_LEVEL and xp >= xp_limiar(nivel + 1):
		nivel += 1
	return nivel


static func _atributos_base() -> Dictionary:
	var a := {}
	for id in TODOS:
		a[id] = MIN_ATRIBUTO
	return a


## Partida nova: nível e pontos da origem, atributos em 1, distribuição inicial pendente.
static func criar(origem: String) -> Dictionary:
	var perfil: Array = ORIGENS.get(origem, ORIGENS["autodidata"])
	var nivel := int(perfil[0])
	return {
		"level": nivel,
		"xp": xp_limiar(nivel),
		POOL_TECNICOS: 0,
		POOL_LIVRES: int(perfil[1]),
		"atributos": _atributos_base(),
		"inicial_concluida": false,
		"operacoes": 0,
		"xp_eventos": [],
		"legado": false,
	}


## Save anterior ao schema 15: nível da origem, atributos em 1, nenhum ponto e
## distribuição inicial considerada feita. Não recebe orçamento nem revê a abertura.
static func migrado(origem: String) -> Dictionary:
	var p := criar(origem)
	p[POOL_LIVRES] = 0
	p["inicial_concluida"] = true
	p["legado"] = true
	return p


## Lê o que veio do save. Números do JSON viram int; valores fora do contrato são limitados.
static func normalizar(d: Dictionary, origem: String) -> Dictionary:
	# Vazio continua vazio (estado sem progressão, como GameState.new()); saves antigos
	# já chegam aqui com o bloco criado pela migração do schema 15.
	if d.is_empty():
		return {}
	var p := criar(origem)
	p["xp"] = clampi(int(d.get("xp", p["xp"])), 0, xp_maximo())
	p["level"] = nivel_por_xp(int(p["xp"]))
	p[POOL_TECNICOS] = maxi(0, int(d.get(POOL_TECNICOS, 0)))
	p[POOL_LIVRES] = maxi(0, int(d.get(POOL_LIVRES, 0)))
	var atributos: Dictionary = d.get("atributos", {})
	for id in TODOS:
		p["atributos"][id] = clampi(int(atributos.get(id, MIN_ATRIBUTO)), MIN_ATRIBUTO, MAX_ATRIBUTO)
	p["inicial_concluida"] = bool(d.get("inicial_concluida", true))
	p["operacoes"] = maxi(0, int(d.get("operacoes", 0)))
	var eventos: Array = []
	for e in d.get("xp_eventos", []):
		eventos.append(str(e))
	p["xp_eventos"] = eventos
	p["legado"] = bool(d.get("legado", false))
	return p


# ---------- Leitura ----------

static func dados(s: GameState) -> Dictionary:
	return s.progressao if s != null else {}


static func ativa(s: GameState) -> bool:
	return s != null and not s.progressao.is_empty()


static func level(s: GameState) -> int:
	return int(dados(s).get("level", 1))


static func valor(s: GameState, id: String) -> int:
	return int(dados(s).get("atributos", {}).get(id, MIN_ATRIBUTO))


static func saldo(s: GameState, pool: String) -> int:
	return int(dados(s).get(pool, 0))


static func no_nivel_maximo(s: GameState) -> bool:
	return level(s) >= MAX_LEVEL


## XP dentro da faixa do nível atual (não o total). No nível máximo é 0.
static func xp_da_faixa(s: GameState) -> int:
	if no_nivel_maximo(s):
		return 0
	return int(dados(s).get("xp", 0)) - xp_limiar(level(s))


## XP da faixa inteira até o próximo nível: nível × 100. No nível máximo é 0.
static func xp_da_proxima(s: GameState) -> int:
	return 0 if no_nivel_maximo(s) else level(s) * XP_POR_LEVEL


static func gate_pendente(s: GameState) -> bool:
	return ativa(s) and not bool(s.progressao.get("inicial_concluida", true))


static func pode_comecar(s: GameState) -> bool:
	return gate_pendente(s) and saldo(s, POOL_LIVRES) == 0


static func eh_hard(id: String) -> bool:
	return HARD.has(id)


## Próximo ID de operação. A interface pega este valor ao abrir a confirmação e
## manda de volta ao confirmar; se outro toque já efetivou, o ID não vale mais.
static func proxima_operacao(s: GameState) -> String:
	return "op-%d" % (int(dados(s).get("operacoes", 0)) + 1)


## "" quando dá para atribuir; senão o motivo. Mesma regra para gate e app Evolução.
static func motivo_bloqueio(s: GameState, id: String, pool: String) -> String:
	if not ativa(s):
		return "sem_progressao"
	if not TODOS.has(id):
		return "atributo_invalido"
	if pool != POOL_TECNICOS and pool != POOL_LIVRES:
		return "pool_invalido"
	if pool == POOL_TECNICOS and not eh_hard(id):
		return "tecnico_so_hard"
	if gate_pendente(s) and pool != POOL_LIVRES:
		return "inicial_so_livres"
	if saldo(s, pool) <= 0:
		return "sem_saldo"
	if valor(s, id) >= MAX_ATRIBUTO:
		return "no_maximo"
	return ""


static func pode_atribuir(s: GameState, id: String, pool: String) -> bool:
	return motivo_bloqueio(s, id, pool) == ""


# ---------- Escrita (só por aqui) ----------

## Gasta 1 ponto do pool e soma 1 no atributo, numa operação só. Devolve false sem
## mexer em nada quando a regra não deixa ou quando o ID não é o da próxima operação.
static func atribuir(s: GameState, id: String, pool: String, operacao: String) -> bool:
	if operacao != proxima_operacao(s):
		return false
	if not pode_atribuir(s, id, pool):
		return false
	var p := s.progressao
	p[pool] = int(p[pool]) - 1
	p["atributos"][id] = int(p["atributos"][id]) + 1
	p["operacoes"] = int(p["operacoes"]) + 1
	return true


## Encerra a distribuição inicial quando não sobra ponto da origem. Uma vez só.
static func comecar_carreira(s: GameState) -> bool:
	if not pode_comecar(s):
		return false
	s.progressao["inicial_concluida"] = true
	return true


## Credita XP de um evento uma vez. Vários níveis de uma vez são permitidos; cada
## transição dá +1 técnico e +1 livre. No nível máximo não há transição nova.
## Devolve {ok, motivo, de, para, niveis}.
static func conceder_xp(s: GameState, quantidade: int, evento: String) -> Dictionary:
	var r := {"ok": false, "motivo": "", "de": level(s), "para": level(s), "niveis": 0}
	if not ativa(s):
		r["motivo"] = "sem_progressao"
	elif gate_pendente(s):
		r["motivo"] = "inicial_pendente"
	elif quantidade <= 0:
		r["motivo"] = "quantidade_invalida"
	elif evento.strip_edges().is_empty():
		r["motivo"] = "evento_sem_id"
	elif s.progressao["xp_eventos"].has(evento):
		r["motivo"] = "evento_repetido"
	elif no_nivel_maximo(s):
		r["motivo"] = "nivel_maximo"
	if r["motivo"] != "":
		return r
	var p := s.progressao
	var antes := int(p["level"])
	p["xp"] = mini(int(p["xp"]) + quantidade, xp_maximo())
	p["level"] = nivel_por_xp(int(p["xp"]))
	var ganhos := int(p["level"]) - antes
	p[POOL_TECNICOS] = int(p[POOL_TECNICOS]) + ganhos * PONTOS_TECNICOS_POR_LEVEL
	p[POOL_LIVRES] = int(p[POOL_LIVRES]) + ganhos * PONTOS_LIVRES_POR_LEVEL
	p["xp_eventos"].append(evento)
	r["ok"] = true
	r["para"] = int(p["level"])
	r["niveis"] = ganhos
	return r


## Total de incrementos que a origem permite até o nível máximo (orçamento + níveis).
static func orcamento_total(origem: String) -> int:
	var perfil: Array = ORIGENS.get(origem, ORIGENS["autodidata"])
	var transicoes := MAX_LEVEL - int(perfil[0])
	return int(perfil[1]) + transicoes * (PONTOS_TECNICOS_POR_LEVEL + PONTOS_LIVRES_POR_LEVEL)
