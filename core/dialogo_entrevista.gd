class_name DialogoEntrevista
extends RefCounted
## Entrevista V2 (ADR 0023): a entrevista vira uma conversa por árvores de diálogo.
## Dados em data/entrevista_v2/dialogos.json; regras aqui; a cena só mostra e repassa toques.
##
## Uma conversa tem 7 respostas: comportamental (2) + técnica da vaga (2) + segunda árvore (2)
## + fechamento (1). Cada resposta soma o delta inteiro (-3 a +5) direto na impressão e mexe
## no nervoso conforme o delta. O resultado usa o domínio que já existe:
## ProcessoSeletivo.impressao_inicial, nervoso_inicial e registrar_entrevista (mínimo 55/65/75).
##
## A sessão é um Dictionary simples, sem save: a entrevista nunca foi salva no meio.
## A ordem das alternativas sai de uma semente da candidatura e fica guardada na sessão,
## então redimensionar, focar ou redesenhar não reembaralha nada.

const CATALOGO := "res://data/entrevista_v2/dialogos.json"
const SCHEMA := 1
const DELTA_MIN := -3
const DELTA_MAX := 5
const NIVEIS := ["estagiario", "junior", "pleno", "senior"]
const NIVEIS_DO_JOGO := ["junior", "pleno", "senior"]
const STACKS_DO_JOGO := ["geral", "front", "back", "mobile", "devops", "dados"]
## Quantas respostas cada caminho de uma árvore tem, por categoria.
const CATEGORIAS := {"tecnica": 2, "comportamental": 2, "fechamento": 1}
const ESPECIALIZACOES := ["front", "backend", "mobile", "devops", "dados", "ia", "qa", "comportamental"]
## Stack da vaga (GeradorVagas) → especializações do catálogo. IA e QA ficam guardadas
## para o ADR 0018; nenhuma vaga do MVP usa essas stacks ainda.
const ESPECIALIZACOES_DA_STACK := {
	"geral": ["front", "backend"], "front": ["front"], "back": ["backend"],
	"mobile": ["mobile"], "devops": ["devops"], "dados": ["dados"],
}
## Perfil de quem entrevista: só dá preferência na escolha das árvores, nunca bloqueia.
const PERFIL_DO_RECRUTADOR := {
	"lia": "rh", "bia": "rh", "carol": "rh", "davi": "tech_lead", "rogerio": "gestor", "caio": "tech_lead",
}
## Nervoso derivado do delta (decisão do proprietário, ADR 0023).
const NERVOSO_RESPOSTA_FRACA := 8      # delta <= 0
const NERVOSO_RESPOSTA_MEDIA := 2      # delta 1 a 3
const NERVOSO_RESPOSTA_FORTE := -4     # delta 4 ou 5
const RESPOSTAS_TOTAIS := 7
## Piada do encerramento ("Tradução: ..."). Não é estado: o estado vem de estado_final().
const RESULTADOS_TRADUZIDOS := ["aprovado", "reprovado", "desligou"]

static var _cache: Dictionary = {}


# ---------- Catálogo ----------

static func carregar(caminho: String = CATALOGO) -> Dictionary:
	if _cache.has(caminho):
		return _cache[caminho]
	var dados: Dictionary = {}
	# Mesmo caminho do BancoPerguntas: o JSON importado vai junto na exportação.
	var recurso = load(caminho) if ResourceLoader.exists(caminho) else null
	var lido = recurso.data if recurso is JSON else (JSON.parse_string(FileAccess.get_file_as_string(caminho)) if FileAccess.file_exists(caminho) else null)
	if lido is Dictionary:
		dados = lido
	else:
		push_error("Catálogo de diálogos ilegível: %s" % caminho)
	_cache[caminho] = dados
	return dados


## Confere o catálogo inteiro. Lista vazia = válido.
static func validar(dados: Dictionary) -> Array[String]:
	var erros: Array[String] = []
	if int(dados.get("schema_version", 0)) != SCHEMA:
		erros.append("schema_version diferente de %d" % SCHEMA)
	var lista = dados.get("entrevistas")
	if not lista is Array or (lista as Array).is_empty():
		erros.append("sem entrevistas")
		return erros
	var vistos := {}
	for e in lista:
		if not e is Dictionary:
			erros.append("entrevista que não é objeto")
			continue
		var aid := str(e.get("id", ""))
		if aid == "" or vistos.has(aid):
			erros.append("id de árvore vazio ou repetido: '%s'" % aid)
		vistos[aid] = true
		erros.append_array(_validar_arvore(e))
	var traducoes = dados.get("traducoes", {})
	if not traducoes is Dictionary:
		erros.append("traducoes não é objeto")
	else:
		for chave in traducoes:
			if not str(chave) in RESULTADOS_TRADUZIDOS:
				erros.append("tradução de resultado desconhecido: %s" % chave)
			var frases = traducoes[chave]
			if not frases is Array or (frases as Array).is_empty():
				erros.append("traducoes.%s vazia" % chave)
				continue
			for f in frases:
				if not f is String or str(f).strip_edges() == "":
					erros.append("traducoes.%s com frase vazia" % chave)
	if erros.is_empty():
		erros.append_array(_validar_cobertura(dados))
	return erros


static func _validar_arvore(e: Dictionary) -> Array[String]:
	var erros: Array[String] = []
	var aid := str(e.get("id", ""))
	var categoria := str(e.get("categoria", ""))
	if not CATEGORIAS.has(categoria):
		erros.append("%s: categoria '%s'" % [aid, categoria])
		return erros
	if str(e.get("especializacao", "")) not in ESPECIALIZACOES:
		erros.append("%s: especialização '%s'" % [aid, e.get("especializacao", "")])
	var niveis = e.get("senioridades")
	if not niveis is Array or (niveis as Array).is_empty():
		erros.append("%s: sem senioridades" % aid)
	else:
		for n in niveis:
			if str(n) not in NIVEIS:
				erros.append("%s: senioridade '%s'" % [aid, n])
	if str(e.get("perfil", "")) == "":
		erros.append("%s: sem perfil" % aid)
	var nos = e.get("nos")
	if not nos is Array or (nos as Array).is_empty():
		erros.append("%s: sem nós" % aid)
		return erros
	var mapa := {}
	var opcoes_vistas := {}
	for no in nos:
		var nid := str(no.get("id", ""))
		if nid == "" or mapa.has(nid):
			erros.append("%s: nó vazio ou repetido '%s'" % [aid, nid])
		mapa[nid] = no
	if not mapa.has(str(e.get("inicio", ""))):
		erros.append("%s: início '%s' não existe" % [aid, e.get("inicio", "")])
		return erros
	for nid in mapa:
		var no: Dictionary = mapa[nid]
		if str(no.get("fala", "")).strip_edges() == "":
			erros.append("%s/%s: fala vazia" % [aid, nid])
		var opcoes = no.get("opcoes")
		if not opcoes is Array or (opcoes as Array).size() < 2 or (opcoes as Array).size() > 4:
			erros.append("%s/%s: precisa de 2 a 4 alternativas" % [aid, nid])
			continue
		var deltas := {}
		var livre := false
		for o in opcoes:
			var oid := str(o.get("id", ""))
			if oid == "" or opcoes_vistas.has(oid):
				erros.append("%s/%s: alternativa vazia ou repetida '%s'" % [aid, nid, oid])
			opcoes_vistas[oid] = true
			if str(o.get("texto", "")).strip_edges() == "":
				erros.append("%s/%s: texto vazio" % [aid, oid])
			if str(o.get("reacao", "")).strip_edges() == "":
				erros.append("%s/%s: reação vazia" % [aid, oid])
			var bruto = o.get("impressao")
			if not (bruto is int or (bruto is float and floorf(bruto) == bruto)):
				erros.append("%s/%s: delta não inteiro" % [aid, oid])
			elif int(bruto) < DELTA_MIN or int(bruto) > DELTA_MAX:
				erros.append("%s/%s: delta %d fora de %d..%d" % [aid, oid, int(bruto), DELTA_MIN, DELTA_MAX])
			else:
				deltas[int(bruto)] = true
			var prox = o.get("proximo")
			if prox != null and not mapa.has(str(prox)):
				erros.append("%s/%s: destino '%s' não existe" % [aid, oid, prox])
			if not o.has("requer"):
				livre = true
		if deltas.size() < 2:
			erros.append("%s/%s: todas as alternativas com o mesmo peso" % [aid, nid])
		if not livre:
			erros.append("%s/%s: sem rota acessível (todas exigem atributo)" % [aid, nid])
	if not erros.is_empty():
		return erros
	# Ramificação, alcance, ciclos e tamanho de cada caminho.
	var inicio: Dictionary = mapa[str(e["inicio"])]
	if categoria != "fechamento":
		var destinos := {}
		for o in inicio["opcoes"]:
			destinos[str(o.get("proximo"))] = true
		if destinos.size() < 2:
			erros.append("%s: o início não ramifica" % aid)
	var alcancados := {}
	var tamanhos := {}
	_percorrer(mapa, str(e["inicio"]), [], alcancados, tamanhos, erros, aid)
	for nid in mapa:
		if not alcancados.has(nid):
			erros.append("%s/%s: nó inalcançável" % [aid, nid])
	for t in tamanhos:
		if int(t) != int(CATEGORIAS[categoria]):
			erros.append("%s: caminho com %d respostas (esperado %d)" % [aid, int(t), int(CATEGORIAS[categoria])])
	return erros


static func _percorrer(mapa: Dictionary, nid: String, caminho: Array, alcancados: Dictionary,
		tamanhos: Dictionary, erros: Array[String], aid: String) -> void:
	if nid in caminho:
		erros.append("%s: ciclo em '%s'" % [aid, nid])
		return
	alcancados[nid] = true
	var novo := caminho.duplicate()
	novo.append(nid)
	for o in mapa[nid]["opcoes"]:
		var prox = o.get("proximo")
		if prox == null:
			tamanhos[novo.size()] = true
		else:
			_percorrer(mapa, str(prox), novo, alcancados, tamanhos, erros, aid)


## Toda vaga do MVP (stack × nível) precisa de pelo menos uma técnica, duas
## comportamentais e um fechamento. Não quer dizer que o tema da stack esteja coberto.
static func _validar_cobertura(dados: Dictionary) -> Array[String]:
	var erros: Array[String] = []
	for nivel in NIVEIS_DO_JOGO:
		if candidatas(dados, "comportamental", "geral", nivel).size() < 2:
			erros.append("cobertura: menos de 2 comportamentais para %s" % nivel)
		if candidatas(dados, "fechamento", "geral", nivel).is_empty():
			erros.append("cobertura: sem fechamento para %s" % nivel)
		for stack in STACKS_DO_JOGO:
			if candidatas(dados, "tecnica", stack, nivel).is_empty():
				erros.append("cobertura: sem técnica para %s %s" % [stack, nivel])
	return erros


## Árvores que servem para a categoria, a stack e o nível, em ordem de id (estável).
static func candidatas(dados: Dictionary, categoria: String, stack: String, nivel: String) -> Array:
	var saida: Array = []
	var especs: Array = ESPECIALIZACOES_DA_STACK.get(stack, ESPECIALIZACOES_DA_STACK["geral"])
	for e in dados.get("entrevistas", []):
		if str(e.get("categoria", "")) != categoria:
			continue
		if nivel not in e.get("senioridades", []):
			continue
		if categoria == "tecnica" and str(e.get("especializacao", "")) not in especs:
			continue
		saida.append(e)
	saida.sort_custom(func(a, b): return str(a["id"]) < str(b["id"]))
	return saida


## Tabela de cobertura (stack|nível → árvores técnicas), para documentação e testes.
static func cobertura(dados: Dictionary) -> Dictionary:
	var saida := {}
	for stack in STACKS_DO_JOGO:
		for nivel in NIVEIS_DO_JOGO:
			var ids: Array = []
			for e in candidatas(dados, "tecnica", stack, nivel):
				ids.append(e["id"])
			saida["%s|%s" % [stack, nivel]] = ids
	return saida


static func perfil_do_recrutador(id: String) -> String:
	return str(PERFIL_DO_RECRUTADOR.get(id, "rh"))


## Escolhe as quatro árvores da conversa. Mesma semente = mesmo roteiro.
static func montar_roteiro(dados: Dictionary, stack: String, nivel: String, perfil: String, semente: int) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var roteiro: Array[String] = []
	var comportamentais := candidatas(dados, "comportamental", stack, nivel)
	var tecnicas := candidatas(dados, "tecnica", stack, nivel)
	var comportamental := _escolher(comportamentais, perfil, rng, roteiro)
	if comportamental != "":
		roteiro.append(comportamental)
	var tecnica := _escolher(tecnicas, perfil, rng, roteiro)
	if tecnica == "":
		tecnica = _escolher(comportamentais, perfil, rng, roteiro)
	if tecnica != "":
		roteiro.append(tecnica)
	# Segunda árvore: outra técnica da mesma stack e nível; sem ela, outra comportamental.
	var segunda := _escolher(tecnicas, perfil, rng, roteiro)
	if segunda == "":
		segunda = _escolher(comportamentais, perfil, rng, roteiro)
	if segunda != "":
		roteiro.append(segunda)
	var fechamento := _escolher(candidatas(dados, "fechamento", stack, nivel), perfil, rng, roteiro)
	if fechamento != "":
		roteiro.append(fechamento)
	return roteiro


static func _escolher(lista: Array, perfil: String, rng: RandomNumberGenerator, usados: Array[String]) -> String:
	var livres: Array = []
	var do_perfil: Array = []
	for e in lista:
		if str(e["id"]) in usados:
			continue
		livres.append(e)
		if str(e.get("perfil", "")) == perfil:
			do_perfil.append(e)
	var pool := do_perfil if not do_perfil.is_empty() else livres
	if pool.is_empty():
		return ""
	return str(pool[rng.randi_range(0, pool.size() - 1)]["id"])


# ---------- Sessão ----------

## Semente de uma tentativa: candidatura + horário marcado. Remarcar muda o horário,
## então é outra tentativa; reabrir a mesma chamada repete o mesmo roteiro e a mesma ordem.
static func semente_da_candidatura(c: Dictionary) -> int:
	return hash("%s|%s" % [str(c.get("id", "")), str(c.get("entrevista_em", ""))])


## semente: null usa a da candidatura. dados: vazio usa o catálogo do jogo.
static func nova_sessao(s: GameState, c: Dictionary, dados: Dictionary = {}, semente = null) -> Dictionary:
	if dados.is_empty():
		dados = carregar()
	var stack := str(c.get("stack", "geral"))
	var nivel := str(c.get("nivel", "junior"))
	var recrutador := str(c.get("recrutador", "lia"))
	var perfil := perfil_do_recrutador(recrutador)
	var sem: int = semente_da_candidatura(c) if semente == null else int(semente)
	var roteiro := montar_roteiro(dados, stack, nivel, perfil, sem)
	var arvores := {}
	var total := 0
	for e in dados.get("entrevistas", []):
		if str(e["id"]) in roteiro:
			arvores[str(e["id"])] = e
	for aid in roteiro:
		total += int(CATEGORIAS.get(str(arvores[aid].get("categoria", "")), 0))
	return {
		"candidatura": str(c.get("id", "")),
		"stack": stack, "nivel": nivel, "perfil": perfil, "semente": sem,
		"roteiro": roteiro, "arvores": arvores, "passo": 0,
		"no": str(arvores[roteiro[0]]["inicio"]) if not roteiro.is_empty() else "",
		"impressao": ProcessoSeletivo.impressao_inicial(s, c),
		"nervoso": ProcessoSeletivo.nervoso_inicial(s, c),
		"respostas": [], "ordens": {}, "total": total,
		"finalizada": roteiro.is_empty(), "encerrada_antes": false, "registrada": false,
	}


static func arvore_atual(sessao: Dictionary) -> Dictionary:
	if bool(sessao["finalizada"]) or int(sessao["passo"]) >= sessao["roteiro"].size():
		return {}
	return sessao["arvores"][sessao["roteiro"][int(sessao["passo"])]]


static func no_atual(sessao: Dictionary) -> Dictionary:
	var arvore := arvore_atual(sessao)
	if arvore.is_empty():
		return {}
	for no in arvore["nos"]:
		if str(no["id"]) == str(sessao["no"]):
			return no
	return {}


static func id_global(arvore_id: String, opcao_id: String) -> String:
	return "%s:%s" % [arvore_id, opcao_id]


static func chave_do_no(sessao: Dictionary) -> String:
	var arvore := arvore_atual(sessao)
	return "" if arvore.is_empty() else "%s/%s" % [arvore["id"], sessao["no"]]


## Ordem das alternativas do nó atual (ids globais). Calculada uma vez e guardada.
static func ordem_do_no(sessao: Dictionary) -> Array:
	var chave := chave_do_no(sessao)
	if chave == "":
		return []
	if not sessao["ordens"].has(chave):
		var arvore := arvore_atual(sessao)
		var ids: Array = []
		for o in no_atual(sessao)["opcoes"]:
			ids.append(id_global(str(arvore["id"]), str(o["id"])))
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%d|%s" % [int(sessao["semente"]), chave])
		for i in range(ids.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t = ids[i]
			ids[i] = ids[j]
			ids[j] = t
		sessao["ordens"][chave] = ids
	return (sessao["ordens"][chave] as Array).duplicate()


## Pergunta atual pronta para mostrar: fala e alternativas na ordem embaralhada.
## Cada alternativa leva o id global, o texto, o delta, a reação e o destino juntos.
static func pergunta_atual(sessao: Dictionary) -> Dictionary:
	var no := no_atual(sessao)
	if no.is_empty():
		return {}
	var arvore := arvore_atual(sessao)
	var por_id := {}
	for o in no["opcoes"]:
		por_id[id_global(str(arvore["id"]), str(o["id"]))] = o
	var opcoes: Array = []
	for gid in ordem_do_no(sessao):
		var o: Dictionary = por_id[gid]
		opcoes.append({"id": gid, "texto": str(o["texto"]), "impressao": int(o["impressao"]),
			"reacao": str(o["reacao"]), "proximo": o.get("proximo")})
	return {"chave": chave_do_no(sessao), "arvore": str(arvore["id"]), "categoria": str(arvore["categoria"]),
		"fala": str(no["fala"]), "opcoes": opcoes}


static func nervoso_do_delta(delta: int) -> int:
	if delta <= 0:
		return NERVOSO_RESPOSTA_FRACA
	if delta <= 3:
		return NERVOSO_RESPOSTA_MEDIA
	return NERVOSO_RESPOSTA_FORTE


## Aplica a resposta uma única vez e avança. Id que não é do nó atual (toque duplo,
## tecla repetida, sessão já encerrada) volta vazio e não muda nada.
static func escolher(sessao: Dictionary, opcao_global: String) -> Dictionary:
	if bool(sessao["finalizada"]):
		return {}
	var pergunta := pergunta_atual(sessao)
	if pergunta.is_empty():
		return {}
	var escolhida: Dictionary = {}
	for o in pergunta["opcoes"]:
		if o["id"] == opcao_global:
			escolhida = o
			break
	if escolhida.is_empty():
		return {}
	var delta := clampi(int(escolhida["impressao"]), DELTA_MIN, DELTA_MAX)
	sessao["impressao"] = clampi(int(sessao["impressao"]) + delta, 0, 100)
	sessao["nervoso"] = clampi(int(sessao["nervoso"]) + nervoso_do_delta(delta), 0, 100)
	var resposta := {
		"chave": pergunta["chave"], "opcao": opcao_global, "texto": escolhida["texto"],
		"delta": delta, "reacao": escolhida["reacao"],
		"impressao": sessao["impressao"], "nervoso": sessao["nervoso"],
	}
	sessao["respostas"].append(resposta)
	var prox = escolhida["proximo"]
	if prox != null:
		sessao["no"] = str(prox)
	else:
		sessao["passo"] = int(sessao["passo"]) + 1
		if int(sessao["passo"]) < sessao["roteiro"].size():
			sessao["no"] = str(sessao["arvores"][sessao["roteiro"][int(sessao["passo"])]]["inicio"])
		else:
			sessao["no"] = ""
			sessao["finalizada"] = true
	return resposta


## Desligar antes do fim: a conversa termina com a impressão que já tem.
static func encerrar(sessao: Dictionary) -> void:
	if bool(sessao["finalizada"]):
		return
	sessao["finalizada"] = true
	sessao["encerrada_antes"] = true
	sessao["no"] = ""


static func respondidas(sessao: Dictionary) -> int:
	return sessao["respostas"].size()


static func nota(sessao: Dictionary) -> int:
	return ProcessoSeletivo.nota_final_entrevista(int(sessao["impressao"]), int(sessao["nervoso"]))


static func meta(sessao: Dictionary) -> int:
	return int(ProcessoSeletivo.IMPRESSAO_MINIMA.get(str(sessao["nivel"]), 65))


## Registra no processo seletivo real, uma vez só. Sem candidatura (modo exemplo) não registra.
static func registrar(s: GameState, sessao: Dictionary) -> Array[String]:
	var eventos: Array[String] = []
	if bool(sessao["registrada"]) or str(sessao["candidatura"]) == "":
		return eventos
	encerrar(sessao)
	sessao["registrada"] = true
	return ProcessoSeletivo.registrar_entrevista(s, str(sessao["candidatura"]), int(sessao["impressao"]), int(sessao["nervoso"]))


## Estado real depois do fim, lido do domínio (nunca do texto satírico):
## "proposta" (aprovado, proposta enviada; contrato só ao aceitar), "reprovada",
## "exemplo" (chamada de treino, nada registrado) ou "nao_registrada" (a candidatura
## saiu da etapa de entrevista antes do registro).
static func estado_final(s: GameState, sessao: Dictionary) -> String:
	if str(sessao.get("candidatura", "")) == "":
		return "exemplo"
	var c := ProcessoSeletivo.candidatura(s, str(sessao["candidatura"]))
	if not bool(sessao.get("registrada", false)) or c.is_empty():
		return "nao_registrada"
	var etapa := str(c.get("etapa", ""))
	if etapa in ["proposta", "reprovada"]:
		return etapa
	# Depois do registro a etapa só muda por ação do jogador (aceitar, recusar, expirar).
	return "proposta" if etapa in ["contratada", "proposta_recusada", "proposta_expirada", "encerrada"] else "nao_registrada"


## Aprovado na conta da sessão (mesma regra de registrar_entrevista).
static func aprovado(sessao: Dictionary) -> bool:
	return nota(sessao) >= meta(sessao)


## Frase satírica do fim, fixa para a mesma tentativa.
static func traducao(sessao: Dictionary, dados: Dictionary = {}) -> String:
	if dados.is_empty():
		dados = carregar()
	var chave := "desligou" if bool(sessao.get("encerrada_antes", false)) else ("aprovado" if aprovado(sessao) else "reprovado")
	var frases: Array = dados.get("traducoes", {}).get(chave, [])
	if frases.is_empty():
		return ""
	return str(frases[posmod(hash("%d|%s" % [int(sessao.get("semente", 0)), chave]), frases.size())])
