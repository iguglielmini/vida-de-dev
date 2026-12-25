class_name Estudos
extends RefCounted
## DevLab V1 (ADR 0019): estudos fora do expediente. Dono das regras de acesso, da
## tentativa e da aplicação do resultado. Só domínio: o Game grava o save, avança o
## relógio e desfaz em memória se a gravação falhar. A UI nunca decide XP nem custo.
##
## Decisões do proprietário (2026-12-24):
## - Tabela por faixa (DevLabRegras): 20/30/40/50/60 min, 5/7/9/11/13 de energia,
##   15/25/35/45/55 XP na correta, metade na parcial, 0 na errada. Repetir paga só a
##   diferença para o melhor XP já ganho no mesmo id. Revisar não paga.
## - Relógio parado com o DevLab aberto; tempo e energia cobrados ao confirmar; um evento
##   obrigatório no meio para o avanço e descarta o resto; cancelar antes de confirmar
##   não custa nada.
## - Save: campo GameState.estudos (schema 16). Save 15 entra vazio, sem XP retroativo.
## - Acesso só fora do expediente, em casa, sem decisão de entrada ou daily pendente,
##   com a distribuição inicial feita. Pausa manual é conferida pelo Game.
##
## Estado em s.estudos:
##   historico: {desafio_id: {melhor_xp, melhor_classe, ultima_classe, tentativas, versao}}
##   aplicadas: {tentativa_id: resultado resumido}  (idempotência; só as últimas LIMITE)
##   ordem_aplicadas: [tentativa_id, ...]
##   seq: contador de tentativas
##   ativa: {tentativa_id, desafio_id, versao}  (vazio quando não há tentativa aberta)

const LIMITE_APLICADAS := 50
const RANKING := {"errada": 0, "parcial": 1, "correta": 2}

static var _catalogo: Array = []


static func catalogo() -> Array:
	if _catalogo.is_empty():
		_catalogo = DevLabRegras.carregar()
	return _catalogo


static func desafio(id: String) -> Dictionary:
	for d in catalogo():
		if str(d.get("id", "")) == id:
			return d
	return {}


static func normalizar(bruto: Dictionary) -> Dictionary:
	var e := {"historico": {}, "aplicadas": {}, "ordem_aplicadas": [], "seq": 0, "ativa": {}}
	if bruto.is_empty():
		return e
	var historico: Dictionary = bruto.get("historico", {})
	for id in historico:
		var h: Dictionary = historico[id]
		e["historico"][str(id)] = {
			"melhor_xp": maxi(0, int(h.get("melhor_xp", 0))),
			"melhor_classe": str(h.get("melhor_classe", "errada")),
			"ultima_classe": str(h.get("ultima_classe", "errada")),
			"tentativas": maxi(0, int(h.get("tentativas", 0))),
			"versao": maxi(1, int(h.get("versao", 1))),
		}
	var aplicadas: Dictionary = bruto.get("aplicadas", {})
	for id in aplicadas:
		var r: Dictionary = aplicadas[id]
		e["aplicadas"][str(id)] = {"desafio_id": str(r.get("desafio_id", "")), "classe": str(r.get("classe", "errada")),
			"xp": maxi(0, int(r.get("xp", 0))), "minutos": maxi(0, int(r.get("minutos", 0))), "energia": maxi(0, int(r.get("energia", 0)))}
	for id in bruto.get("ordem_aplicadas", []):
		if e["aplicadas"].has(str(id)):
			e["ordem_aplicadas"].append(str(id))
	e["seq"] = maxi(0, int(bruto.get("seq", 0)))
	var ativa: Dictionary = bruto.get("ativa", {})
	if not ativa.is_empty():
		e["ativa"] = {"tentativa_id": str(ativa.get("tentativa_id", "")), "desafio_id": str(ativa.get("desafio_id", "")), "versao": int(ativa.get("versao", 1))}
	return e


static func estado(s: GameState) -> Dictionary:
	if s.estudos.is_empty() or not s.estudos.has("historico"):
		s.estudos = normalizar(s.estudos)
	return s.estudos


# ---------- Acesso ----------

## Motivo para não abrir o DevLab agora, ou "" quando pode. A pausa manual é do Game.
static func motivo_bloqueio(s: GameState) -> String:
	if s == null:
		return "Sem partida."
	if not s.fim_de_jogo.is_empty():
		return "A carreira terminou."
	if Progressao.gate_pendente(s):
		return "Defina suas habilidades antes de estudar."
	if not Progressao.ativa(s):
		return "Progressão indisponível neste save."
	var j: Dictionary = s.trabalho.get("jornada", {})
	if not s.emprego.is_empty() and int(j.get("dia", 0)) == s.dia:
		if str(j.get("fase", "")) == "trajeto" or str(j.get("local", "casa")) != "casa":
			return "Você não está em casa."
		if bool(j.get("iniciou", false)) and not bool(j.get("fechada", false)):
			return "Expediente em andamento. Estude depois do trabalho."
		var a: Dictionary = j.get("agenda_daily", {})
		if bool(a.get("alerta", false)) and str(a.get("status", "")) == "convocada":
			return "A daily está chamando."
	if not s.emprego.is_empty() and Trabalho.decisao_entrada_pendente(s):
		return "Decida o expediente antes de estudar."
	if s.minuto >= GameClock.FIM_DIA:
		return "Tarde demais. Hora de dormir."
	return ""


static func atributo(s: GameState, area: String) -> int:
	return Progressao.valor(s, area) if Progressao.HARD.has(area) else Progressao.MIN_ATRIBUTO


## Por que este desafio não pode começar agora, ou "".
static func motivo_desafio(s: GameState, d: Dictionary) -> String:
	if d.is_empty():
		return "Desafio desconhecido."
	var c := DevLabRegras.custo(int(d.get("faixa", 0)))
	if c.is_empty():
		return "Faixa inválida."
	if not DevLabRegras.habilitado(d, atributo(s, str(d.get("area", "")))):
		return "Requer %s %d+." % [Progressao.NOMES.get(str(d.get("area", "")), "habilidade"), (int(d["faixa"]) - 1) * 20 + 1]
	if s.energia < int(c["energia"]):
		return "Energia insuficiente (precisa de %d)." % int(c["energia"])
	return ""


## DTO que a UI recebe. Nada aqui é autoritativo.
static func perfil(s: GameState) -> Dictionary:
	var e := estado(s)
	var atributos := {}
	for area in DevLabRegras.AREAS:
		atributos[area] = atributo(s, area)
	return {"nivel": Progressao.level(s), "xp_faixa": Progressao.xp_da_faixa(s), "xp_proxima": Progressao.xp_da_proxima(s),
		"nivel_maximo": Progressao.no_nivel_maximo(s), "energia": s.energia, "atributos": atributos,
		"historico": (e["historico"] as Dictionary).duplicate(true)}


# ---------- Tentativa ----------

## Abre uma tentativa com id único e persistível. Uma por vez; a anterior não confirmada
## é descartada sem custo (cancelar antes de confirmar não custa nada).
static func iniciar(s: GameState, desafio_id: String) -> Dictionary:
	var bloqueio := motivo_bloqueio(s)
	if not bloqueio.is_empty():
		return {"ok": false, "motivo": bloqueio}
	var d := desafio(desafio_id)
	var motivo := motivo_desafio(s, d)
	if not motivo.is_empty():
		return {"ok": false, "motivo": motivo}
	var e := estado(s)
	e["seq"] = int(e["seq"]) + 1
	var tentativa := "est-%d-%d" % [s.dia, int(e["seq"])]
	e["ativa"] = {"tentativa_id": tentativa, "desafio_id": desafio_id, "versao": int(d.get("versao", 1))}
	return {"ok": true, "tentativa_id": tentativa, "desafio_id": desafio_id}


static func cancelar(s: GameState, tentativa_id: String) -> bool:
	var e := estado(s)
	if str(e["ativa"].get("tentativa_id", "")) != tentativa_id or tentativa_id.is_empty():
		return false
	e["ativa"] = {}
	return true


## Avalia a submission imutável contra o catálogo canônico e aplica: energia, XP pelo
## motor de progressão (evento "estudo:<tentativa>") e histórico. Repetir o mesmo id de
## tentativa devolve o resultado já aplicado, sem custo nem XP de novo. Não avança o
## relógio: devolve `minutos` para o Game.
static func aplicar(s: GameState, tentativa_id: String, submission: Dictionary) -> Dictionary:
	var e := estado(s)
	if e["aplicadas"].has(tentativa_id):
		var antigo: Dictionary = (e["aplicadas"][tentativa_id] as Dictionary).duplicate(true)
		antigo["ok"] = true
		antigo["repetida"] = true
		antigo["tentativa_id"] = tentativa_id
		return antigo
	var ativa: Dictionary = e["ativa"]
	if tentativa_id.is_empty() or str(ativa.get("tentativa_id", "")) != tentativa_id:
		return {"ok": false, "motivo": "Tentativa não está aberta."}
	var d := desafio(str(ativa.get("desafio_id", "")))
	var motivo := motivo_desafio(s, d)
	if not motivo.is_empty():
		return {"ok": false, "motivo": motivo}
	var avaliacao := DevLabRegras.avaliar(d, submission)
	if not bool(avaliacao.get("ok", false)):
		return avaliacao
	var historico: Dictionary = e["historico"]
	var h: Dictionary = historico.get(str(d["id"]), {"melhor_xp": 0, "melhor_classe": "errada", "ultima_classe": "errada", "tentativas": 0, "versao": int(d.get("versao", 1))})
	var premio := DevLabRegras.recompensa(d, avaliacao, int(h.get("melhor_xp", 0)))
	var classe := str(avaliacao["classe"])
	var xp := int(premio["xp"])
	var concedido := 0
	var niveis := 0
	if xp > 0:
		var r := Progressao.conceder_xp(s, xp, "estudo:%s" % tentativa_id)
		if bool(r.get("ok", false)):
			concedido = xp
			niveis = int(r.get("niveis", 0))
	s.energia = clampi(s.energia - int(premio["energia"]), 0, 100)
	var melhor := classe if int(RANKING.get(classe, 0)) >= int(RANKING.get(str(h.get("melhor_classe", "errada")), 0)) else str(h["melhor_classe"])
	historico[str(d["id"])] = {"melhor_xp": int(premio["melhor_xp"]), "melhor_classe": melhor, "ultima_classe": classe,
		"tentativas": int(h.get("tentativas", 0)) + 1, "versao": int(d.get("versao", 1))}
	var resumo := {"desafio_id": str(d["id"]), "classe": classe, "xp": concedido, "minutos": int(premio["minutos"]), "energia": int(premio["energia"])}
	e["aplicadas"][tentativa_id] = resumo
	e["ordem_aplicadas"].append(tentativa_id)
	while e["ordem_aplicadas"].size() > LIMITE_APLICADAS:
		e["aplicadas"].erase(e["ordem_aplicadas"].pop_front())
	e["ativa"] = {}
	var resultado: Dictionary = avaliacao.duplicate(true)
	resultado.merge(resumo, true)
	resultado["tentativa_id"] = tentativa_id
	resultado["melhor_xp"] = int(premio["melhor_xp"])
	resultado["niveis"] = niveis
	resultado["area"] = str(d["area"])
	resultado["catalog_versao"] = int(d.get("versao", 1))
	return resultado


## Quantos minutos do custo cabem antes do próximo evento obrigatório de hoje (aviso de
## entrada do expediente, chamada da daily). O fim do dia é tratado pela própria
## Simulation. O resto do custo é descartado (decisão do proprietário).
static func minutos_ate_evento(s: GameState, minutos: int) -> int:
	var limite := s.minuto + maxi(0, minutos)
	if not s.emprego.is_empty() and Trabalho.dia_util(s):
		var j: Dictionary = s.trabalho.get("jornada", {})
		if not bool(j.get("iniciou", false)) and not bool(j.get("fechada", false)) and not bool(j.get("entrada_adiada", false)):
			var aviso := Trabalho.aviso_entrada(s)
			if aviso > s.minuto and aviso < limite:
				limite = aviso
		var chamada := Trabalho.minuto_da_chamada(s)
		if chamada > s.minuto and chamada < limite:
			limite = chamada
	return maxi(0, limite - s.minuto)
