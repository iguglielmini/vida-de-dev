class_name Contratacao
extends RefCounted
## Propostas, vínculo atual e calendário. Banco cuida da folha e do crédito dos salários.

const DIAS_PARA_RESPONDER := 3


## Congela as condições ao candidatar. O anúncio pode sumir sem alterar o contrato.
static func condicoes_da_vaga(v: Dictionary, grupo: String, lugar: String) -> Dictionary:
	var contrato := str(v.get("contrato", "CLT remoto"))
	var dias: Array[int] = []
	for dia in v.get("dias_de_trabalho", [1, 2, 3, 4, 5]):
		if int(dia) >= 1 and int(dia) <= 7 and not dias.has(int(dia)):
			dias.append(int(dia))
	if dias.is_empty():
		dias.assign([1, 2, 3, 4, 5])
	return {
		"salario": Catalogo.salario_da_vaga(v, grupo, lugar),
		"contrato": contrato,
		"pais": Feriados.pais_da_regiao(grupo, lugar),
		"escala": str(v.get("escala", "Seg a sex, 9h às 18h")),
		"dias_de_trabalho": dias,
		"pagamento": "clt" if contrato.begins_with("CLT") else str(v.get("pagamento", "dia_10")),
	}


static func montar_proposta(condicoes: Dictionary, dia: int) -> Dictionary:
	var p := condicoes.duplicate(true)
	var ultimo_dia := dia + DIAS_PARA_RESPONDER - 1
	p["prazo"] = ultimo_dia * ProcessoSeletivo.MINUTOS_POR_DIA + GameClock.FIM_DIA
	var inicio := ultimo_dia + 1
	while not p.get("dias_de_trabalho", [1, 2, 3, 4, 5]).has(GameClock.dia_da_semana(inicio)) or not Feriados.nome(inicio, str(p.get("pais", ""))).is_empty():
		inicio += 1
	p["inicio_dia"] = inicio
	return p


static func oferecer(s: GameState, c: Dictionary) -> void:
	c["proposta"] = montar_proposta(c["condicoes"], s.dia)
	ProcessoSeletivo.enviar_mensagem(s, "RH · " + str(c["empresa"]), "Temos uma proposta pra você!",
		"Queremos você como %s! Confira as condições abaixo. O café é ilimitado; o prazo para responder, não." % c["cargo"],
		{"tipo": "proposta", "candidatura": c["id"]})


static func pode_responder(s: GameState, c: Dictionary) -> bool:
	var p: Dictionary = c.get("proposta", {})
	return c.get("etapa", "") == "proposta" and not p.is_empty() and ProcessoSeletivo.agora(s) <= int(p.get("prazo", 0))


static func expirar(s: GameState, c: Dictionary) -> Array[String]:
	if c.get("etapa", "") != "proposta" or pode_responder(s, c):
		return []
	c["etapa"] = "proposta_expirada"
	c["dia_resultado"] = s.dia
	ProcessoSeletivo.enviar_mensagem(s, "RH · " + str(c["empresa"]), "A proposta venceu",
		"O prazo para %s acabou. A pressa era nossa, mas a culpa ficou com você. Nova tentativa em 30 dias." % c["cargo"])
	return ["proposta_expirada", "mensagem_nova"]


static func recusar(s: GameState, id: String) -> Array[String]:
	var c := ProcessoSeletivo.candidatura(s, id)
	if not pode_responder(s, c):
		return []
	c["etapa"] = "proposta_recusada"
	c["dia_resultado"] = s.dia
	ProcessoSeletivo.enviar_mensagem(s, "RH · " + str(c["empresa"]), "Proposta recusada",
		"Recebemos sua resposta. Vamos procurar outra pessoa apaixonada por desafios. Nova tentativa em 30 dias.")
	return ["proposta_recusada", "mensagem_nova"]


static func aceitar(s: GameState, id: String) -> Array[String]:
	var c := ProcessoSeletivo.candidatura(s, id)
	if not pode_responder(s, c) or not Trabalho.pode_dormir(s):
		return []
	Trabalho.fechar_antes_de_dormir(s)
	var chefe := sortear_chefe(s, c)
	Banco.encerrar_emprego(s)
	var anterior := ProcessoSeletivo.candidatura(s, str(s.emprego.get("candidatura", "")))
	if not anterior.is_empty():
		anterior["etapa"] = "encerrada"
		anterior["dia_resultado"] = s.dia
	s.emprego = c["proposta"].duplicate(true)
	s.emprego.erase("prazo")
	s.emprego.merge({"candidatura": id, "vaga": c["vaga"], "empresa": c["empresa"],
		"cargo": c["cargo"], "stack": c.get("stack", "back"), "chefe": chefe, "aceita_dia": s.dia})
	s.dias_de_trabalho.assign(s.emprego.get("dias_de_trabalho", [1, 2, 3, 4, 5]))
	s.emprego["pagamentos"] = proximos_pagamentos(s.emprego, s.dia)
	c["etapa"] = "contratada"
	c["dia_resultado"] = s.dia
	c["chefe"] = chefe
	s.estresse = clampi(s.estresse + int(Catalogo.chefe(chefe)["estresse"]), 0, 100)
	s.humor = clampi(s.humor + 10, 0, 100)
	# Os outros processos continuam abertos; só existe um emprego atual.
	ProcessoSeletivo.enviar_mensagem(s, Catalogo.assinatura(Catalogo.chefe(chefe), c["empresa"]),
		"Contrato fechado!", "Seu início é em %s. %s" % [GameClock.formatar_data(int(s.emprego["inicio_dia"])), Catalogo.chefe(chefe)["saudacao"]])
	var eventos: Array[String] = ["contratado", "mensagem_nova"]
	eventos.append_array(Banco.atualizar(s))
	return eventos


## Sorteio determinístico, sem repetir o chefe do vínculo anterior.
static func sortear_chefe(s: GameState, c: Dictionary) -> String:
	var candidatos: Array[String] = []
	for chefe in Catalogo.CHEFES:
		if chefe["id"] != s.emprego.get("chefe", ""):
			candidatos.append(chefe["id"])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s.semente, c["id"], c["empresa"]])
	return candidatos[rng.randi_range(0, candidatos.size() - 1)]


## Calendário civil. CLT: 15/30 (último dia em fevereiro); PJ: mês seguinte.
## Os valores líquidos e o crédito no saldo são tratados pelo Banco.
static func proximos_pagamentos(emprego: Dictionary, a_partir: int) -> Array[Dictionary]:
	var agenda: Array[Dictionary] = []
	if emprego.is_empty():
		return agenda
	var inicio := maxi(int(emprego.get("inicio_dia", 1)), int(emprego.get("banco_inicio", 1)))
	var regra := str(emprego.get("pagamento", "dia_10"))
	var primeiro_mes := Calendario.indice_mes(inicio)
	var mes := maxi(primeiro_mes, Calendario.indice_mes(a_partir))
	while agenda.size() < 2:
		var base := Calendario.inicio_mes(mes) - 1
		if regra == "clt":
			for dia_mes in [15, 30]:
				var dia: int = Calendario.dia_no_mes(mes, dia_mes)
				if dia >= maxi(inicio, a_partir) and agenda.size() < 2:
					agenda.append({"dia": dia, "tipo": "Adiantamento (40%)" if dia_mes == 15 else "Saldo do mês"})
		elif mes > primeiro_mes:
			var dia := base + 10
			if regra == "quinto_util":
				dia = base
				var uteis := 0
				while uteis < 5:
					dia += 1
					if Feriados.dia_util(dia, str(emprego.get("pais", ""))):
						uteis += 1
			if dia >= a_partir:
				agenda.append({"dia": dia, "tipo": "Pagamento do mês anterior"})
		mes += 1
	return agenda


## v5 guardava só empresa/cargo: recupera os termos no feed ou no catálogo antigo.
## Propostas antigas ganham prazo novo e uma mensagem acionável, uma única vez.
static func migrar_save(d: Dictionary) -> void:
	d["emprego"] = {}
	for c in d.get("candidaturas", []):
		var v: Dictionary = Catalogo.vaga(str(c.get("vaga", "")))
		for anuncio in d.get("vagas", []):
			if anuncio.get("id", "") == c.get("vaga", ""):
				v = anuncio
				break
		if v.is_empty():
			v = {"salario": {"junior": 0.45, "pleno": 1.0, "senior": 1.6}.get(c.get("nivel", "junior"), 0.45)}
		c["condicoes"] = condicoes_da_vaga(v, str(d.get("regiao_grupo", "brasil")), str(d.get("regiao_lugar", "Paraíba")))
		if c.get("etapa", "") != "proposta":
			continue
		c["proposta"] = montar_proposta(c["condicoes"], int(d.get("dia", 1)))
		var acao := {"tipo": "proposta", "candidatura": c["id"]}
		var encontrada := false
		for m in d.get("mensagens", []):
			if m.get("assunto", "") == "Temos uma proposta pra você!" and str(m.get("de", "")).ends_with(str(c["empresa"])) and m.get("acao", {}).is_empty():
				m["acao"] = acao
				m["texto"] = "Sua proposta está disponível. Confira as condições abaixo e responda dentro do prazo."
				m["lida"] = false
				encontrada = true
				break
		if not encontrada:
			d["contador_ids"] = int(d.get("contador_ids", 0)) + 1
			if not d.has("mensagens"):
				d["mensagens"] = []
			d["mensagens"].append({"id": "m%d" % d["contador_ids"], "de": "RH · " + str(c["empresa"]),
				"assunto": "Temos uma proposta pra você!", "texto": "Confira as condições abaixo. O café já está no fogo.",
				"dia": int(d.get("dia", 1)), "minuto": int(d.get("minuto", GameClock.INICIO_DIA)), "lida": false, "acao": acao})
