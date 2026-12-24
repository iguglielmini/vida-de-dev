class_name QuadroSprint
extends RefCounted
## Expediente V2, lote 2 (ADR 0025): sprint de 10 dias úteis, features e atividades em pontos
## Fibonacci, bugs como retrabalho separado e desafios por stack e senioridade.
## Só domínio: Trabalho chama, a cena só lê. Os dados ficam em s.trabalho["sprint"] (versao 2),
## sem campo novo no GameState.
##
## Regras confirmadas pelo proprietário (2026-12-24):
## - A estimativa é planejamento (prazo, colunas, indicadores). Cada atividade continua sendo
##   um bloco de 90 min com um desafio.
## - Correta conclui sem bug; parcial conclui e abre card de bug com 2 pontos; errada não conclui
##   e abre card de bug com 10 pontos (1 ponto por bug). A mesma regra vale no card de bug.
## - A estimativa original nunca muda: retrabalho é somado à parte.

const FIBONACCI := [1, 2, 3, 5, 8, 13, 21]
const ESTIMATIVA := {1: "4 h", 2: "1 dia", 3: "2 dias", 5: "3 dias", 8: "4 dias", 13: "5 dias", 21: "1 sprint"}
## Dias úteis de calendário que cada estimativa ocupa no planejamento (prazo da feature).
const DIAS_ESTIMATIVA := {1: 1, 2: 1, 3: 2, 5: 3, 8: 4, 13: 5, 21: 10}
const DIAS_SPRINT := 10
const CAPACIDADE := 21
const PONTOS_POR_BUG := 1
const BUGS_PARCIAL := 2
const BUGS_ERRADA := 10
## Como cada feature se divide em atividades: a soma é exatamente a pontuação da feature.
const DIVISOES := {21: [8, 5, 3, 2, 2, 1], 13: [5, 3, 2, 2, 1], 8: [3, 2, 2, 1], 5: [2, 2, 1], 3: [2, 1], 2: [1, 1], 1: [1]}
## Planos de sprint com capacidade cheia (21 pontos).
const PLANOS := [[13, 8], [8, 8, 5], [13, 5, 3], [21]]
const NIVEIS := ["junior", "pleno", "senior"]
const ARQUIVO := "res://data/expediente_v2/desafios.json"
const COLUNAS := ["A FAZER", "EM ANDAMENTO / REVISÃO", "CONCLUÍDO"]

static var _dados: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var texto := FileAccess.get_file_as_string(ARQUIVO)
		var lido = JSON.parse_string(texto)
		_dados = lido if lido is Dictionary else {}
	return _dados


static func eh_v2(sprint: Dictionary) -> bool:
	return int(sprint.get("versao", 1)) >= 2


## Senioridade do emprego atual: nível da candidatura, ou o cargo ("Júnior", "Pleno", "Sênior").
static func nivel_do_emprego(s: GameState) -> String:
	var nivel := str(s.emprego.get("nivel", ""))
	if not NIVEIS.has(nivel):
		for c in s.candidaturas:
			if str(c.get("id", "")) == str(s.emprego.get("candidatura", "")):
				nivel = str(c.get("nivel", ""))
				break
	if NIVEIS.has(nivel):
		return nivel
	var cargo := str(s.emprego.get("cargo", "")).to_lower()
	if cargo.contains("sênior") or cargo.contains("senior"):
		return "senior"
	if cargo.contains("pleno"):
		return "pleno"
	return "junior"


static func _dias_uteis_a_partir(s: GameState, inicio: int, quantidade: int) -> int:
	# Devolve o último dia útil depois de contar `quantidade` dias de trabalho a partir de `inicio`.
	var dia := inicio
	var contados := 0
	var guarda := 0
	while guarda < 120:
		if Trabalho.dia_util_em(s, dia):
			contados += 1
			if contados >= quantidade:
				return dia
		dia += 1
		guarda += 1
	return dia


## Sprint nova: features que somam a capacidade, cada uma dividida em atividades cuja soma é a
## pontuação da feature. `carregados` são cards pendentes da sprint anterior (com a feature).
static func criar_sprint(s: GameState, numero: int, carregados: Array = [], features_carregadas: Array = []) -> Dictionary:
	var stack := DesafiosTrabalho.stack(s)
	var catalogo: Dictionary = dados()
	var nomes_features: Array = catalogo.get("features", {}).get(stack, ["Feature"])
	var nomes_atividades: Array = catalogo.get("atividades", {}).get(stack, ["Atividade"])
	var restante := 0
	for c in carregados:
		if str(c.get("etapa", "")) != "concluida":
			restante += int(c.get("pontos", 1))
	var plano: Array = []
	if restante == 0:
		plano = PLANOS[posmod(s.semente + numero, PLANOS.size())].duplicate()
	else:
		var livre := maxi(0, CAPACIDADE - restante)
		while livre > 0:
			var maior := 1
			for f in FIBONACCI:
				if f <= livre:
					maior = f
			plano.append(maior)
			livre -= maior
	var sprint := {"versao": 2, "dias": DIAS_SPRINT, "decorridos": 0, "inicio_dia": s.dia,
		"features": [], "tarefas": [], "entregas": 0, "numero": numero}
	for f in features_carregadas:
		sprint["features"].append((f as Dictionary).duplicate(true))
	for c in carregados:
		var copia: Dictionary = (c as Dictionary).duplicate(true)
		copia["id"] = sprint["tarefas"].size()
		sprint["tarefas"].append(copia)
	var dia_inicio := s.dia
	for i in plano.size():
		var pontos := int(plano[i])
		var fid := "F-%d.%d" % [numero, i + 1]
		var prazo := _dias_uteis_a_partir(s, dia_inicio, int(DIAS_ESTIMATIVA[pontos]))
		sprint["features"].append({"id": fid, "nome": str(nomes_features[posmod(s.semente + numero + i, nomes_features.size())]),
			"pontos": pontos, "inicio_dia": dia_inicio, "prazo_dia": prazo})
		dia_inicio = prazo + 1
		var divisao: Array = DIVISOES[pontos]
		for k in divisao.size():
			var id: int = sprint["tarefas"].size()
			sprint["tarefas"].append({
				"id": id, "codigo": "T-%d.%02d" % [numero, id + 1], "feature": fid, "tipo": "atividade",
				"titulo": str(nomes_atividades[posmod(k + i + numero, nomes_atividades.size())]),
				"pontos": int(divisao[k]), "etapa": "a_fazer", "bugs": 0, "tentativas": 0,
				"variante": posmod(s.semente + numero + id, 3), "bug": false,
			})
	return sprint


## Save anterior ao Expediente V2: a sprint em andamento termina como está (mesmos dias e
## tarefas). Cada tarefa vira um card de 1 ponto numa feature "Backlog legado"; quem estava em
## revisão volta para andamento (falta um desafio). Nenhum bug é criado retroativamente.
static func migrar_legado(s: GameState) -> void:
	var sprint: Dictionary = s.trabalho.get("sprint", {})
	if sprint.is_empty() or eh_v2(sprint):
		return
	var cards: Array = []
	for t in sprint.get("tarefas", []):
		var etapa := str(t.get("etapa", "a_fazer"))
		cards.append({"id": cards.size(), "codigo": "L-%02d" % (cards.size() + 1), "feature": "F-legado", "tipo": "atividade",
			"titulo": str(t.get("titulo", "Tarefa")), "pontos": 1,
			"etapa": "andamento" if etapa == "revisao" else etapa, "bugs": 0, "tentativas": int(t.get("tentativas", 0)),
			"variante": int(t.get("variante", 0)), "bug": false, "legado": true})
	var fim := _dias_uteis_a_partir(s, s.dia, maxi(1, int(sprint.get("dias", 10)) - int(sprint.get("decorridos", 0))))
	sprint["features"] = [{"id": "F-legado", "nome": "Backlog da sprint anterior", "pontos": cards.size(), "inicio_dia": s.dia, "prazo_dia": fim}]
	sprint["tarefas"] = cards
	sprint["versao"] = 2
	sprint["inicio_dia"] = s.dia
	sprint["numero"] = int(s.trabalho.get("sprint_numero", 1))


# ---------- Leitura ----------

static func coluna(card: Dictionary) -> int:
	var etapa := str(card.get("etapa", "a_fazer"))
	return 0 if etapa == "a_fazer" else (2 if etapa == "concluida" else 1)


static func soma_coluna(sprint: Dictionary, col: int) -> int:
	var soma := 0
	for c in sprint.get("tarefas", []):
		if coluna(c) == col:
			soma += int(c.get("pontos", 0))
	return soma


static func feature(sprint: Dictionary, id: String) -> Dictionary:
	for f in sprint.get("features", []):
		if str(f.get("id", "")) == id:
			return f
	return {}


## Primeira feature com trabalho pendente (atividade ou bug). Vazio quando tudo foi entregue.
static func feature_atual(sprint: Dictionary) -> Dictionary:
	for f in sprint.get("features", []):
		for c in sprint.get("tarefas", []):
			if str(c.get("feature", "")) == str(f["id"]) and str(c.get("etapa", "")) != "concluida":
				return f
	return {}


## Indicadores calculados dos cards, nunca guardados: planejados (estimativa original das
## atividades), retrabalho (bugs), esforço total, concluídos e restantes. Sem feature, a sprint toda.
static func indicadores(sprint: Dictionary, feature_id: String = "") -> Dictionary:
	var r := {"planejados": 0, "retrabalho": 0, "esforco": 0, "concluidos": 0, "restantes": 0, "bugs": 0, "progresso": 0.0}
	for c in sprint.get("tarefas", []):
		if feature_id != "" and str(c.get("feature", "")) != feature_id:
			continue
		var pontos := int(c.get("pontos", 0))
		if str(c.get("tipo", "atividade")) == "bug":
			r["retrabalho"] += pontos
		else:
			r["planejados"] += pontos
		r["bugs"] += int(c.get("bugs", 0))
		if str(c.get("etapa", "")) == "concluida":
			r["concluidos"] += pontos
	r["esforco"] = int(r["planejados"]) + int(r["retrabalho"])
	r["restantes"] = int(r["esforco"]) - int(r["concluidos"])
	r["progresso"] = 0.0 if int(r["esforco"]) == 0 else float(r["concluidos"]) / float(r["esforco"])
	return r


# ---------- Desafio ----------

static func _pool(s: GameState, card: Dictionary) -> Array:
	var stack := DesafiosTrabalho.stack(s)
	var por_stack: Dictionary = dados().get(stack, dados().get("back", {}))
	return por_stack.get(nivel_do_emprego(s), por_stack.get("junior", []))


## Desafio do card no formato que a cena e o Trabalho já usam. Alternativas embaralhadas de
## forma estável por partida, card e tentativa (reabrir não muda a ordem da mesma tentativa).
## Cards de índice par usam os desafios visuais que já existiam (prévia, login, pipeline); no card
## de bug, o desafio de revisão. Cards ímpares usam o catálogo novo por stack e senioridade.
static func criar_desafio(s: GameState, id: int) -> Dictionary:
	var card: Dictionary = s.trabalho["sprint"]["tarefas"][id]
	if id % 2 == 0:
		var classico := DesafiosTrabalho.criar(s, id, str(card.get("tipo", "")) == "bug")
		classico["nivel"] = nivel_do_emprego(s)
		if str(card.get("tipo", "")) == "bug":
			classico["pergunta"] = "Bug em %s · %s" % [str(card.get("origem_codigo", "")), str(classico["pergunta"])]
		return classico
	var pool := _pool(s, card)
	var item: Dictionary = pool[posmod(int(card.get("variante", 0)) + (1 if str(card.get("tipo", "")) == "bug" else 0), pool.size())]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s.semente, int(s.trabalho.get("sprint_numero", 1)), id, int(card.get("tentativas", 0))])
	var ordem := [0, 1, 2, 3]
	for i in range(3, 0, -1):
		var k := rng.randi_range(0, i)
		var tmp = ordem[i]
		ordem[i] = ordem[k]
		ordem[k] = tmp
	var opcoes: Array[String] = []
	for k in ordem:
		opcoes.append(str(item["opcoes"][k]))
	var bug := str(card.get("tipo", "")) == "bug"
	var pergunta := ("Bug em %s · %s" % [str(card.get("origem_codigo", "")), str(item["pergunta"])]) if bug else str(item["pergunta"])
	return {"tarefa": id, "stack": DesafiosTrabalho.stack(s), "nivel": nivel_do_emprego(s), "tipo": "agente" if DesafiosTrabalho.stack(s) == "dados" else "codigo",
		"pergunta": pergunta, "titulo": str(item["titulo"]), "item": str(item["id"]),
		"opcoes": opcoes, "correta": ordem.find(0), "parcial": ordem.find(1),
		"explicacao": str(item["explicacao"]), "inicio": s.minuto, "prazo": s.minuto + 60,
		"eliminadas": [], "poderes": [], "selecao": -1}


# ---------- Resultado ----------

## Aplica a regra 0/2/10 no card. resposta: "correta", "parcial" ou "errada".
## Devolve {"concluiu": bool, "bugs": int, "bug_card": int (-1 sem card novo)}.
static func aplicar_resultado(s: GameState, id: int, resposta: String) -> Dictionary:
	var sprint: Dictionary = s.trabalho["sprint"]
	var card: Dictionary = sprint["tarefas"][id]
	var vazio := {"concluiu": false, "bugs": 0, "bug_card": -1}
	# Uma tentativa só aplica uma vez, inclusive depois de salvar e carregar.
	if card.get("resultado_aplicado", false):
		return vazio
	if str(card.get("etapa", "")) == "concluida":
		return vazio
	card["resultado_aplicado"] = true
	card["tentativas"] = int(card.get("tentativas", 0)) + 1
	var r := {"concluiu": false, "bugs": 0, "bug_card": -1}
	match resposta:
		"correta":
			card["etapa"] = "concluida"
			r["concluiu"] = true
		"parcial":
			card["etapa"] = "concluida"
			r["concluiu"] = true
			r["bugs"] = BUGS_PARCIAL
		_:
			card["etapa"] = "andamento"
			r["bugs"] = BUGS_ERRADA
	if int(r["bugs"]) > 0:
		card["bugs"] = int(card.get("bugs", 0)) + int(r["bugs"])
		card["bug"] = true
		r["bug_card"] = _abrir_bug(sprint, card, int(r["bugs"]))
	if r["concluiu"]:
		sprint["entregas"] = int(sprint.get("entregas", 0)) + 1
	return r


static func _abrir_bug(sprint: Dictionary, origem: Dictionary, bugs: int) -> int:
	var origem_id := int(origem.get("id", -1))
	var tentativa := int(origem.get("tentativas", 0))
	for existente in sprint.get("tarefas", []):
		if str(existente.get("tipo", "")) == "bug" and int(existente.get("origem", -2)) == origem_id \
				and int(existente.get("origem_tentativa", -1)) == tentativa:
			return int(existente.get("id", -1))
	var id: int = sprint["tarefas"].size()
	sprint["tarefas"].append({
		"id": id, "codigo": "B-%d.%02d" % [int(sprint.get("numero", 1)), id + 1], "feature": str(origem.get("feature", "")), "tipo": "bug",
		"titulo": "Corrigir %d bug%s de %s" % [bugs, "" if bugs == 1 else "s", str(origem.get("codigo", ""))],
		"origem": int(origem.get("id", -1)), "origem_codigo": str(origem.get("codigo", "")),
		"origem_tentativa": int(origem.get("tentativas", 0)),
		"pontos": bugs * PONTOS_POR_BUG, "etapa": "a_fazer", "bugs": 0, "tentativas": 0,
		"variante": int(origem.get("variante", 0)), "bug": false,
	})
	return id


## Fim da sprint: meta cumprida quando todas as atividades planejadas foram concluídas.
static func meta_cumprida(sprint: Dictionary) -> bool:
	for c in sprint.get("tarefas", []):
		if str(c.get("tipo", "atividade")) != "bug" and str(c.get("etapa", "")) != "concluida":
			return false
	return true


## Cards pendentes e as features deles, para a próxima sprint.
static func pendencias(sprint: Dictionary) -> Dictionary:
	var cards: Array = []
	var ids := {}
	for c in sprint.get("tarefas", []):
		if str(c.get("etapa", "")) != "concluida":
			cards.append((c as Dictionary).duplicate(true))
			ids[str(c.get("feature", ""))] = true
	var features: Array = []
	for f in sprint.get("features", []):
		if ids.has(str(f.get("id", ""))):
			features.append((f as Dictionary).duplicate(true))
	return {"cards": cards, "features": features}
