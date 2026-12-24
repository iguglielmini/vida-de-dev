class_name Linkadao
extends RefCounted
## Regras de apresentação do Linkadão, sem interface.
## Transforma as vagas do save numa "oportunidade" para a tela, filtra a lista e conversa com o
## ProcessoSeletivo. Não decide contratação, não calcula economia nova e não grava save: o salário
## vem de Catalogo.salario_da_vaga, a candidatura de ProcessoSeletivo.candidatar.

const FILTROS := ["regiao", "nivel", "stack", "modalidade", "contratacao", "salario"]
const MODALIDADES := ["remoto", "híbrido", "presencial"]
const NIVEIS := ["junior", "pleno", "senior"]
## Faixa salarial relativa ao salário de pleno do lugar do jogador (mesma base do Catalogo).
const LIMITE_BAIXA := 0.7
const LIMITE_ALTA := 1.2
const ORDEM_FAIXAS := ["baixa", "media", "alta", "oculto"]


# ---------- Leitura da vaga ----------

static func modalidade(v: Dictionary) -> String:
	var contrato := str(v.get("contrato", "")).to_lower()
	for m in MODALIDADES:
		if contrato.ends_with(m):
			return m
	var local := str(v.get("local", "")).to_lower()
	for m in MODALIDADES:
		if local.begins_with(m):
			return m
	return "remoto"


## "CLT", "PJ", "Freela fixo": o contrato sem a modalidade.
static func contratacao(v: Dictionary) -> String:
	var contrato := str(v.get("contrato", "")).strip_edges()
	var m := modalidade(v)
	if contrato.to_lower().ends_with(m):
		contrato = contrato.substr(0, contrato.length() - m.length()).strip_edges()
	return contrato if not contrato.is_empty() else "CLT"


## Salário em centavos pela regra existente, ou -1 quando a vaga esconde.
static func salario(s: GameState, v: Dictionary) -> int:
	if v.get("salario_oculto", false):
		return -1
	return Catalogo.salario_da_vaga(v, s.regiao_grupo, s.regiao_lugar)


static func faixa_salarial(s: GameState, v: Dictionary) -> String:
	var valor := salario(s, v)
	if valor < 0:
		return "oculto"
	var pleno := int(Catalogo.lugar(s.regiao_grupo, s.regiao_lugar)["salario_pleno"])
	if valor < pleno * LIMITE_BAIXA:
		return "baixa"
	if valor > pleno * LIMITE_ALTA:
		return "alta"
	return "media"


static func rotulo_faixa(s: GameState, faixa: String) -> String:
	var pleno := int(Catalogo.lugar(s.regiao_grupo, s.regiao_lugar)["salario_pleno"])
	var baixa := Finance.formatar_curto(roundi(pleno * LIMITE_BAIXA / 10000.0) * 10000, s.moeda)
	var alta := Finance.formatar_curto(roundi(pleno * LIMITE_ALTA / 10000.0) * 10000, s.moeda)
	match faixa:
		"baixa":
			return CatalogoLinkadao.texto("faixas_salario.baixa", "Até %s") % baixa
		"media":
			return CatalogoLinkadao.texto("faixas_salario.media", "%s a %s") % [baixa, alta]
		"alta":
			return CatalogoLinkadao.texto("faixas_salario.alta", "Acima de %s") % alta
	return CatalogoLinkadao.texto("faixas_salario.oculto", "A combinar")


static func texto_salario(s: GameState, v: Dictionary) -> String:
	var valor := salario(s, v)
	if valor < 0:
		return CatalogoLinkadao.texto("detalhe.salario_oculto", "A combinar")
	return Finance.formatar_curto(valor, s.moeda) + "/mês"


## Empresa do catálogo: pelo id gravado na vaga, ou pelo nome (vagas e candidaturas antigas).
static func empresa_da_vaga(v: Dictionary) -> Dictionary:
	var id := str(v.get("empresa_id", ""))
	if not id.is_empty():
		var e := CatalogoLinkadao.empresa(id)
		if not e.is_empty():
			return e
	var nome := str(v.get("empresa", ""))
	for e in CatalogoLinkadao.empresas():
		if e.get("nome_ficticio", "") == nome:
			return e
	return {}


## País ou mercado da empresa; vaga sem catálogo usa o nome da região do jogador.
static func regiao(s: GameState, v: Dictionary) -> String:
	var e := empresa_da_vaga(v)
	if not e.is_empty():
		return str(e.get("mercado_proposto", ""))
	return str(Catalogo.REGIOES.get(s.regiao_grupo, {}).get("nome", ""))


static func nome_stack(stack: String) -> String:
	return CatalogoLinkadao.texto("stacks." + stack, stack.capitalize())


static func nome_modalidade(m: String) -> String:
	return CatalogoLinkadao.texto("modalidades." + m, m.capitalize())


## Dados prontos para a tela. Nada aqui altera a vaga ou o save.
static func oportunidade(s: GameState, v: Dictionary) -> Dictionary:
	var e := empresa_da_vaga(v)
	var vantagens: Array = []
	var desvantagens: Array = []
	if not e.is_empty():
		vantagens.append_array(e.get("vantagens", []))
		desvantagens.append_array(e.get("onus", []))
	var beneficio := str(v.get("beneficio", "")).trim_prefix("Benefícios: ")
	if not beneficio.is_empty():
		vantagens.append(beneficio)
	desvantagens.append(CatalogoLinkadao.texto("detalhe.na_pratica", "Na prática: ") + Catalogo.lado_negativo_da_vaga(v))
	var nivel := str(v.get("nivel", "junior"))
	return {
		"id": str(v.get("id", "")),
		"empresa": str(v.get("empresa", "")),
		"empresa_id": str(e.get("id_proposto", "")),
		"setor": str(e.get("setor", "")),
		"regiao": regiao(s, v),
		"cor": str(v.get("cor", "3f6fc4")),
		"cargo": str(v.get("cargo", "")),
		"nivel": nivel,
		"nivel_nome": str(GeradorVagas.NOME_NIVEL.get(nivel, nivel)),
		"stack": str(v.get("stack", "")),
		"stack_nome": nome_stack(str(v.get("stack", ""))),
		"modalidade": modalidade(v),
		"contratacao": contratacao(v),
		"local": str(v.get("local", "")),
		"salario": salario(s, v),
		"salario_texto": texto_salario(s, v),
		"faixa": faixa_salarial(s, v),
		"escala": str(v.get("escala", "")),
		"requisito": str(v.get("requisito", "")),
		"descricao": v.get("descricao", []),
		"frase": str(e.get("frase_recrutamento", "")),
		"vantagens": vantagens,
		"desvantagens": desvantagens,
		"selos": v.get("selos", []),
		"candidatos": int(v.get("candidatos", 0)),
		"postada_dia": int(v.get("postada_dia", s.dia)),
		"expira_dia": int(v.get("expira_dia", s.dia)),
		"nova": int(v.get("postada_dia", -1)) == s.dia,
		"stack_jogador": int(s.stacks.get(str(v.get("stack", "")), 0)),
		"perguntas": int(ProcessoSeletivo.PERGUNTAS.get(nivel, 5)),
		"nota_minima": int(ProcessoSeletivo.NOTA_MINIMA.get(nivel, 60)),
	}


# ---------- Lista, busca e filtros ----------

## Feed na ordem do app: mais nova primeiro.
static func ordenadas(s: GameState) -> Array:
	var vagas: Array = s.vagas.duplicate()
	vagas.sort_custom(func(a, b): return int(a["postada_dia"]) > int(b["postada_dia"]) \
		or (int(a["postada_dia"]) == int(b["postada_dia"]) and str(a["id"]).naturalnocasecmp_to(str(b["id"])) > 0))
	return vagas


static func valor_do_filtro(s: GameState, v: Dictionary, campo: String) -> String:
	match campo:
		"regiao":
			return regiao(s, v)
		"nivel":
			return str(v.get("nivel", ""))
		"stack":
			return str(v.get("stack", ""))
		"modalidade":
			return modalidade(v)
		"contratacao":
			return contratacao(v)
		"salario":
			return faixa_salarial(s, v)
	return ""


## Opções de um filtro, só com valores que existem no feed agora: [[valor, rótulo], ...].
static func opcoes(s: GameState, campo: String) -> Array:
	var vistos: Array = []
	for v in s.vagas:
		var valor := valor_do_filtro(s, v, campo)
		if not valor.is_empty() and not vistos.has(valor):
			vistos.append(valor)
	var ordem: Array = []
	match campo:
		"nivel":
			ordem = NIVEIS
		"stack":
			ordem = GeradorVagas.TITULOS.keys()
		"modalidade":
			ordem = MODALIDADES
		"salario":
			ordem = ORDEM_FAIXAS
	if ordem.is_empty():
		vistos.sort()
	else:
		vistos.sort_custom(func(a, b): return ordem.find(a) < ordem.find(b))
	var lista: Array = []
	for valor in vistos:
		lista.append([valor, rotulo_opcao(s, campo, valor)])
	return lista


static func rotulo_opcao(s: GameState, campo: String, valor: String) -> String:
	match campo:
		"nivel":
			return str(GeradorVagas.NOME_NIVEL.get(valor, valor))
		"stack":
			return nome_stack(valor)
		"modalidade":
			return nome_modalidade(valor)
		"salario":
			return rotulo_faixa(s, valor)
	return valor


## Filtros vazios ou ausentes valem "todos". A busca ignora maiúsculas e acentos.
static func filtrar(s: GameState, filtros: Dictionary, busca := "") -> Array:
	var termo := _normalizar(busca)
	var lista: Array = []
	for v in ordenadas(s):
		var passa := true
		for campo in FILTROS:
			var esperado := str(filtros.get(campo, ""))
			if not esperado.is_empty() and valor_do_filtro(s, v, campo) != esperado:
				passa = false
				break
		if passa and not termo.is_empty():
			var e := empresa_da_vaga(v)
			var alvo := _normalizar(" ".join([v.get("cargo", ""), v.get("empresa", ""), nome_stack(str(v.get("stack", ""))),
				e.get("setor", ""), v.get("local", ""), GeradorVagas.NOME_NIVEL.get(str(v.get("nivel", "")), "")]))
			passa = alvo.contains(termo)
		if passa:
			lista.append(v)
	return lista


static func filtros_ativos(filtros: Dictionary) -> int:
	var n := 0
	for campo in FILTROS:
		if not str(filtros.get(campo, "")).is_empty():
			n += 1
	return n


static func _normalizar(texto: String) -> String:
	var t := texto.to_lower().strip_edges()
	for par in [["á", "a"], ["à", "a"], ["â", "a"], ["ã", "a"], ["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		t = t.replace(par[0], par[1])
	return t


# ---------- Candidatura (pelo ProcessoSeletivo) ----------

static func vaga_aberta(s: GameState, vaga_id: String) -> Dictionary:
	for v in s.vagas:
		if v["id"] == vaga_id:
			return v
	return {}


## O que o botão da vaga faz agora: {texto, acao, destaque, dica}.
## acao: "candidatar", "teste", "entrevista", "proposta" ou "" (só informa).
static func estado(s: GameState, vaga_id: String) -> Dictionary:
	var c := ProcessoSeletivo.situacao(s, vaga_id)
	var r := {"texto": "", "acao": "", "destaque": false, "dica": "", "etapa": str(c.get("etapa", ""))}
	if ProcessoSeletivo.pode_candidatar(s, vaga_id):
		var de_novo: bool = c.get("etapa", "") == "sem_resposta"
		r["texto"] = _t("estados.candidatar_de_novo" if de_novo else "estados.candidatar")
		if de_novo:
			r["dica"] = _t("estados.sem_resposta_dica") % (s.dia - int(c.get("dia_envio", s.dia)))
		r["acao"] = "candidatar"
		r["destaque"] = true
		return r
	match c.get("etapa", ""):
		"enviada":
			var dias := s.dia - int(c.get("dia_envio", s.dia))
			r["texto"] = _t("estados.enviada") if dias < 2 else _t("estados.sem_resposta") % dias
		"teste":
			r["texto"] = _t("estados.teste")
			r["acao"] = "teste"
			r["destaque"] = true
		"aprovada":
			r["texto"] = _t("estados.aprovada")
		"entrevista":
			if ProcessoSeletivo.janela_entrevista(s, c) == "aberta":
				r["texto"] = _t("estados.entrevista_aberta")
				r["acao"] = "entrevista"
				r["destaque"] = true
			else:
				var em := int(c["entrevista_em"])
				r["texto"] = _t("estados.entrevista") % [GameClock.nome_dia(ProcessoSeletivo.dia_de(em)), GameClock.formatar_hora(em % ProcessoSeletivo.MINUTOS_POR_DIA)]
		"proposta":
			r["texto"] = _t("estados.proposta")
			r["acao"] = "proposta"
			r["destaque"] = true
		"contratada":
			r["texto"] = _t("estados.contratada")
		_:
			if s.emprego.get("vaga", "") == vaga_id:
				r["texto"] = _t("estados.contratada")
			else:
				r["texto"] = _t("estados.bloqueada") % ProcessoSeletivo.dias_para_refazer(s, vaga_id)
	return r


## Candidata pela regra existente e diz qual aviso mostrar.
## {ok, popup, dias, eventos}. Não cria candidatura fora do ProcessoSeletivo.
static func candidatar(s: GameState, vaga_id: String) -> Dictionary:
	var v := vaga_aberta(s, vaga_id)
	if v.is_empty():
		return {"ok": false, "popup": "vaga_encerrada", "dias": 0, "eventos": []}
	if not ProcessoSeletivo.pode_candidatar(s, vaga_id):
		var c := ProcessoSeletivo.situacao(s, vaga_id)
		if not c.is_empty() and ProcessoSeletivo.ATIVAS.has(c.get("etapa", "")):
			return {"ok": false, "popup": "candidatura_duplicada", "dias": 0, "eventos": []}
		return {"ok": false, "popup": "bloqueada", "dias": ProcessoSeletivo.dias_para_refazer(s, vaga_id), "eventos": []}
	var eventos := ProcessoSeletivo.candidatar(s, v)
	return {"ok": not eventos.is_empty(), "popup": "candidatura_enviada" if not eventos.is_empty() else "candidatura_duplicada", "dias": 0, "eventos": eventos}


## Histórico do jogador, mais recente primeiro, com o mesmo estado do botão da vaga.
static func candidaturas(s: GameState) -> Array:
	var lista: Array = []
	for i in range(s.candidaturas.size() - 1, -1, -1):
		var c: Dictionary = s.candidaturas[i]
		var e := empresa_da_vaga({"empresa": c.get("empresa", "")})
		var valor := salario_candidatura(s, c)
		var ultima: bool = ProcessoSeletivo.situacao(s, str(c.get("vaga", ""))).get("id", "") == c.get("id", "")
		lista.append({
			"id": str(c.get("id", "")),
			"vaga": str(c.get("vaga", "")),
			"empresa": str(c.get("empresa", "")),
			"empresa_id": str(e.get("id_proposto", "")),
			"cargo": str(c.get("cargo", "")),
			"nivel_nome": str(GeradorVagas.NOME_NIVEL.get(str(c.get("nivel", "")), "")),
			"etapa": str(c.get("etapa", "")),
			"etapa_nome": CatalogoLinkadao.texto("etapas." + str(c.get("etapa", "")), str(c.get("etapa", ""))),
			"dia_envio": int(c.get("dia_envio", 0)),
			"salario_texto": Finance.formatar_curto(valor, s.moeda) + "/mês" if valor > 0 else (_t("detalhe.salario_oculto") if salario_oculto_na_candidatura(s, c) else ""),
			"estado": estado(s, str(c.get("vaga", ""))) if ultima else {"texto": "", "acao": "", "destaque": false},
		})
	return lista


## Salário congelado na candidatura, ou -1 enquanto não deve aparecer.
## Sátira intencional: anúncio "A combinar" segue "A combinar" durante todo o processo
## e o valor só é revelado quando chega a proposta (e nas etapas depois dela).
static func salario_candidatura(s: GameState, c: Dictionary) -> int:
	var condicoes: Dictionary = c.get("condicoes", {})
	var valor := int(condicoes.get("salario", -1))
	if valor <= 0:
		return -1
	var proposta: Dictionary = c.get("proposta", {})
	if not proposta.is_empty():
		return valor
	return -1 if salario_oculto_na_candidatura(s, c) else valor


## O anúncio escondia o salário? Save antigo sem o campo: procura o anúncio no feed
## e no catálogo. Sem anúncio para conferir, não revela.
static func salario_oculto_na_candidatura(s: GameState, c: Dictionary) -> bool:
	if c.has("salario_oculto"):
		return bool(c["salario_oculto"])
	var id := str(c.get("vaga", ""))
	for v in s.vagas:
		if str(v.get("id", "")) == id:
			return bool(v.get("salario_oculto", false))
	var v_catalogo := Catalogo.vaga(id)
	if not v_catalogo.is_empty():
		return bool(v_catalogo.get("salario_oculto", false))
	return true


static func _t(caminho: String) -> String:
	return CatalogoLinkadao.texto(caminho, caminho)
