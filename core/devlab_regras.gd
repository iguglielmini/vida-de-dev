class_name DevLabRegras
extends RefCounted
## DevLab V1 (ADR 0019): motor puro de avaliação e recompensa dos estudos.
## Origem: pacote devlab_v1 (demo/core/devlab_regras.gd), adaptado aos ids reais do jogo
## (`back` em vez de `backend`, como Progressao.HARD). Sem nó, sem autoload, sem save.
## Tabela aprovada pelo proprietário em 2026-12-24 (minutos, energia e XP por faixa;
## parcial = metade arredondada para baixo; repetir paga só a diferença para o melhor XP).
const AREAS := ["front", "back", "devops", "ia", "qa"]
const CATALOGO := "res://data/devlab/catalogo.json"
## O catálogo do pacote usa `backend`; o jogo usa `back`. Traduzido ao carregar.
const AREA_DO_CATALOGO := {"backend": "back"}
const MODOS := ["debugger", "layout", "system", "incident", "query", "ai", "qa"]
const XP := [15,25,35,45,55]
const TEMPO := [20,30,40,50,60]
const ENERGIA := [5,7,9,11,13]

## Catálogo canônico: lista de desafios com área já no id do jogo. Cópia nova a cada chamada.
static func carregar(caminho: String = CATALOGO) -> Array:
	var bruto = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	var lista: Array = []
	if not bruto is Dictionary:
		return lista
	for d in bruto.get("desafios", []):
		if not d is Dictionary:
			continue
		var item: Dictionary = d.duplicate(true)
		item["area"] = str(AREA_DO_CATALOGO.get(str(item.get("area", "")), str(item.get("area", ""))))
		item["faixa"] = int(item.get("faixa", 0))
		item["versao"] = int(item.get("versao", 1))
		lista.append(item)
	return lista

static func faixa(atributo: int) -> int:
	return clampi(ceili(clampi(atributo,1,100)/20.0),1,5)

static func custo(band: int) -> Dictionary:
	if band < 1 or band > 5:
		return {}
	return {"minutos": TEMPO[band-1], "energia": ENERGIA[band-1], "xp_max": XP[band-1]}

static func habilitado(d: Dictionary, atributo: int) -> bool:
	return int(d.get("faixa",99)) <= faixa(atributo)

static func embaralhar(opcoes: Array, seed_: int) -> Array:
	var ret := opcoes.duplicate(true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in range(ret.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var tmp = ret[i]
		ret[i] = ret[j]
		ret[j] = tmp
	return ret

static func _invalid(reason: String) -> Dictionary:
	return {"ok":false,"motivo":reason}

static func _result(classe: String, explicacao: String, checks: Array = []) -> Dictionary:
	return {"ok":true,"classe":classe,"explicacao":explicacao,"checks":checks}

static func _check(label: String, ok: bool) -> Dictionary:
	return {"texto":label,"ok":ok}

static func _score(checks: Array, penalty: int, explanation: String) -> Dictionary:
	var passed := 0
	for c in checks:
		if c.ok:
			passed += 1
	var effective := maxi(0,passed-penalty)
	var classe := "errada"
	if passed == checks.size() and penalty == 0:
		classe = "correta"
	elif effective*100 >= checks.size()*60:
		classe = "parcial"
	return _result(classe,explanation,checks)

static func _has_int(items: Array, n: int) -> bool:
	for item in items:
		if int(item)==n:
			return true
	return false

static func _unique(items: Array) -> bool:
	var seen := {}
	for item in items:
		if seen.has(item):
			return false
		seen[item] = true
	return true

static func avaliar(d: Dictionary, submission: Dictionary) -> Dictionary:
	match String(d.get("modo","")):
		"debugger","incident","query","ai":
			var id := String(submission.get("alternativa",""))
			for a in d.get("alternativas",[]):
				if a.id == id:
					return _result(a.classe,a.explicacao)
			return _invalid("Alternativa desconhecida.")
		"layout":
			var cfg: Dictionary = d.config
			for key in ["mobile","desktop","gap","altura"]:
				var value = submission.get(key,null)
				if not (value is int or value is float) or not is_equal_approx(float(value),float(int(value))):
					return _invalid("Valor de layout deve ser inteiro.")
			var m := int(submission.get("mobile",0))
			var t := int(submission.get("desktop",0))
			var gap := int(submission.get("gap",0))
			var h := int(submission.get("altura",0))
			if not _has_int(cfg.mobile_cols,m) or not _has_int(cfg.desktop_cols,t) or not _has_int(cfg.gaps,gap) or not _has_int(cfg.button_heights,h):
				return _invalid("Configuração fora do catálogo.")
			var w1 := (375.0-32-(m-1)*gap)/m
			var w2 := (768.0-32-(t-1)*gap)/t
			var checks := [
				_check("Colunas no mobile",m == int(cfg.required_mobile)),
				_check("Colunas no tablet",t == int(cfg.required_desktop)),
				_check("Largura mínima dos cards nos dois tamanhos",minf(w1,w2) >= int(cfg.min_card)),
				_check("Espaçamento dentro da faixa",gap >= int(cfg.min_gap) and gap <= int(cfg.max_gap)),
				_check("Altura mínima do CTA",h >= int(cfg.min_button))]
			var ret := _score(checks,0,"Cards: %.1f px no mobile e %.1f px no tablet. %s" % [w1,w2,d.conceito])
			ret["metricas"] = {"card_mobile":w1,"card_tablet":w2,"altura":h,"gap":gap}
			return ret
		"system":
			var cfg: Dictionary = d.config
			var edges = submission.get("arestas",[])
			if not edges is Array or not _unique(edges):
				return _invalid("Arestas inválidas ou repetidas.")
			for edge in edges:
				if not edge is String:
					return _invalid("Aresta inválida.")
				var parts: PackedStringArray = edge.split(">")
				if parts.size()!=2 or parts[0]==parts[1] or not parts[0] in cfg.nodes or not parts[1] in cfg.nodes:
					return _invalid("Aresta fora do cenário.")
			var checks := []
			for i in range(cfg.required.size()):
				checks.append(_check(cfg.checks[i], cfg.required[i] in edges))
			var penalty := 0
			for e in edges:
				if not e in cfg.allowed:
					penalty += 1
			var ret := _score(checks,penalty,d.conceito)
			ret["extras_invalidos"] = penalty
			return ret
		"qa":
			var cfg: Dictionary = d.config
			var picked = submission.get("casos",[])
			if not picked is Array or not _unique(picked) or picked.size() > int(cfg.budget):
				return _invalid("Seleção inválida ou acima do orçamento.")
			var valid_ids := []
			for item in cfg.cases:
				valid_ids.append(item.id)
			for id in picked:
				if not id in valid_ids:
					return _invalid("Caso desconhecido.")
			var checks := []
			for item in cfg.cases:
				if item.id in cfg.required:
					checks.append(_check(item.texto,item.id in picked))
			var penalty := 0
			for id in picked:
				if not id in cfg.required:
					penalty += 1
			return _score(checks,penalty,d.conceito)
	return _invalid("Modo desconhecido.")

## Premiação acumulada máxima por id e versão sem farm.
## Preservar histórico de aprendizagem ao atualizar conteúdo; não dar XP de novo
## por uma mera revisão editorial. O adaptador usa o id permanente.
static func recompensa(d: Dictionary, avaliacao: Dictionary, melhor_xp: int) -> Dictionary:
	if not bool(avaliacao.get("ok",false)):
		return {}
	var c := custo(int(d.faixa))
	var bruto := 0
	match String(avaliacao.classe):
		"correta": bruto = c.xp_max
		"parcial": bruto = floori(c.xp_max/2.0)
	var previo := clampi(melhor_xp,0,int(c.xp_max))
	return {"xp":maxi(0,bruto-previo),"melhor_xp":maxi(previo,bruto),"minutos":c.minutos,"energia":c.energia}
