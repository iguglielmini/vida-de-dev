class_name Trabalho
extends RefCounted
## Máquina de estados do expediente. Tudo persiste: viagem, desafio, sprint e resumo.
## Aparência de colega: chaves ausentes vêm de Aparencia.padrao(). Todo colega declara um
## cabelo com arte no Paper Doll; o padrão "baguncado" não tem arte e cairia no BonecoDev.
const COLEGAS := [
	{"nome": "Nina", "fala": "Vamos reproduzir antes de culpar a rede.", "ajuda": 2, "aparencia": {"sexo": "f", "cabelo": "cacheado", "pele": "8a5a3a", "cor_roupa": "3f8fd6"}},
	{"nome": "Beto", "fala": "Na minha máquina funciona. Ela aceita visitas.", "ajuda": 1, "aparencia": {"cabelo": "curto", "barba": true, "corpo": "gordo", "cor_roupa": "3fa060"}},
	{"nome": "Lia", "fala": "Esse TODO já pode votar.", "ajuda": 3, "aparencia": {"sexo": "f", "altura": "alto", "cabelo": "longo", "cor_roupa": "8e5bd6"}},
	{"nome": "Caio", "fala": "Abri um ticket para descobrir onde abre ticket.", "ajuda": 1, "aparencia": {"cabelo": "curto", "oculos": true, "corpo": "magro", "pele": "c08552", "cor_roupa": "f2c14e"}},
]
## Entrada antecipada (Expediente V2, ADR 0025): a partir de 30 minutos DE JOGO antes do
## início do contrato a entrada conta como pontual. Em tempo real: 30 s no ritmo normal,
## 20 s no rápido e 10 s no máximo. Não é uma janela em segundos reais.
const JANELA_ENTRADA := 30
## Presencial recebe o aviso para sair 2 horas de jogo antes do início (o trajeto mais longo).
const ANTECEDENCIA_PRESENCIAL := 120

static func horario(s: GameState) -> Dictionary:
	var escala := str(s.emprego.get("escala", ""))
	var inicio := 540
	if escala.contains("7h às 16h"):
		inicio = 420
	elif escala.contains("8h às 17h") or escala.contains("daily às 8h"):
		inicio = 480
	return {"inicio": int(s.emprego.get("entrada_minuto", inicio)), "fim": int(s.emprego.get("saida_minuto", inicio + 540))}

static func dia_util(s: GameState) -> bool:
	return dia_util_em(s, s.dia)

## Mesmo critério de dia_util para qualquer dia (planejamento de prazo das features).
static func dia_util_em(s: GameState, dia: int) -> bool:
	return not s.emprego.is_empty() and dia >= maxi(int(s.emprego.get("inicio_dia", 1)), int(s.emprego.get("trabalho_inicio_dia", 1))) and GameClock.eh_dia_util(dia, s.dias_de_trabalho) and (dia < int(s.emprego.get("feriados_inicio_dia", 1)) or Feriados.nome(dia, Feriados.pais(s)).is_empty())

static func remoto(s: GameState) -> bool:
	if int(s.trabalho.get("home_dia", 0)) == s.dia:
		return true
	var contrato := str(s.emprego.get("contrato", "")).to_lower()
	if contrato.contains("híbrido"):
		return GameClock.dia_da_semana(s.dia) in [2, 4] # escritório seg/qua/sex
	return contrato.contains("remoto")

static func hora_acordar(s: GameState) -> int:
	return mini(GameClock.INICIO_DIA, int(horario(s)["inicio"]) - 120) if dia_util(s) and not remoto(s) else GameClock.INICIO_DIA

static func preparar(s: GameState) -> void:
	if s.emprego.is_empty():
		return
	var vinculo := str(s.emprego.get("candidatura", "emprego"))
	if s.trabalho.get("vinculo", "") != vinculo:
		s.trabalho = {"vinculo": vinculo, "onboarding": false, "manual": false, "confianca": 60,
			"sprint_numero": 0, "historico": [], "resumo": "", "ultimo_dia": s.dia - 1}
		_nova_sprint(s)
	# Expediente V2: sprint de save antigo vira quadro com pontos, sem mudar dias nem estado.
	if not QuadroSprint.eh_v2(s.trabalho.get("sprint", {})):
		QuadroSprint.migrar_legado(s)
	var j: Dictionary = s.trabalho.get("jornada", {})
	if int(j.get("dia", 0)) != s.dia:
		s.trabalho["aviso"] = ""
		s.trabalho["jornada"] = {"dia": s.dia, "fase": "pronto", "local": "casa", "daily": false,
			"pausas": 0, "almoco": false, "blocos": 0, "entregas": 0, "atraso": 0,
			"interrupcao": false, "fechada": false, "colega": posmod(s.semente + s.dia, COLEGAS.size())}

	AgendaTrabalho.preparar(s)

## Expediente V2: sprint de 10 dias úteis com features e atividades em pontos Fibonacci
## (QuadroSprint). Pendências da sprint anterior entram primeiro, com a feature de origem.
static func _nova_sprint(s: GameState, pendencias: Dictionary = {}) -> void:
	var t := s.trabalho
	t["sprint_numero"] = int(t.get("sprint_numero", 0)) + 1
	t["sprint"] = QuadroSprint.criar_sprint(s, int(t["sprint_numero"]), pendencias.get("cards", []), pendencias.get("features", []))

static func colega(s: GameState) -> Dictionary:
	return COLEGAS[int(s.trabalho.get("jornada", {}).get("colega", 0)) % COLEGAS.size()]

static func _nota(s: GameState, texto: String) -> void:
	s.trabalho["aviso"] = texto

static func _confianca(s: GameState, delta: int) -> void:
	s.trabalho["confianca"] = clampi(int(s.trabalho.get("confianca", 60)) + delta, 0, 100)

static func _gastar(s: GameState, minutos: int, energia: int = 0, estresse: int = 0) -> Array[String]:
	s.energia = clampi(s.energia - energia, 0, 100)
	s.estresse = clampi(s.estresse + estresse, 0, 100)
	# Expediente V2, lote 3: ação que avança o relógio não atravessa a chamada da daily.
	# Para no minuto da convocação; o saldo de duração fica em jornada.saldo_acao e retoma
	# depois da daily, sem perder nem duplicar minutos.
	var limite := minuto_da_chamada(s)
	if limite >= 0 and s.minuto < limite and s.minuto + minutos > limite:
		var usado := limite - s.minuto
		var j: Dictionary = s.trabalho.get("jornada", {})
		j["saldo_acao"] = {"minutos": minutos - usado}
		_nota(s, "A daily chamou no meio do caminho. O resto continua depois.")
		return Simulation.avancar_tempo(s, usado)
	return Simulation.avancar_tempo(s, minutos)


## Consome o saldo de uma ação interrompida pela daily. Energia e estresse já foram
## cobrados na primeira parte; aqui só o tempo restante anda.
static func _retomar_saldo(s: GameState) -> Array[String]:
	var j: Dictionary = s.trabalho.get("jornada", {})
	var saldo: Dictionary = j.get("saldo_acao", {})
	j.erase("saldo_acao")
	var minutos := int(saldo.get("minutos", 0))
	if minutos <= 0:
		return []
	return _gastar(s, minutos)

## Minuto em que a daily agendada ou adiada vai chamar hoje, ou -1.
static func minuto_da_chamada(s: GameState) -> int:
	var j: Dictionary = s.trabalho.get("jornada", {})
	var a: Dictionary = j.get("agenda_daily", {})
	if a.is_empty() or not dia_util(s) or j.get("fechada", false) or str(a.get("status", "")) not in ["agendada", "adiada"]:
		return -1
	return int(a.get("proxima", a.get("hora", -1)))

const XP_POR_PONTO := 50
const DURACAO_DAILY := 15

## Concede XP de uma atividade concluída: 50 por ponto Fibonacci, uma vez por card
## (ID de evento estável no motor de progressão). Bug não paga XP. Sem retroativo.
static func _pagar_xp(s: GameState, card: Dictionary) -> Array[String]:
	if str(card.get("tipo", "atividade")) == "bug" or card.get("xp_pago", false):
		return []
	var evento := "trabalho:%s:%s" % [str(s.emprego.get("candidatura", "emprego")), str(card.get("codigo", card.get("id", "")))]
	var quantidade := XP_POR_PONTO * maxi(1, int(card.get("pontos", 1)))
	var r := Progressao.conceder_xp(s, quantidade, evento)
	if not r["ok"]:
		# Evento já creditado (save/load ou replay): marca o card e não paga de novo.
		if str(r.get("motivo", "")) == "evento_repetido":
			card["xp_pago"] = true
		return []
	card["xp_pago"] = true
	s.trabalho["ultimo_xp"] = {"xp": quantidade, "card": str(card.get("codigo", "")), "de": int(r["de"]), "para": int(r["para"]), "minuto": s.minuto, "dia": s.dia}
	var ev: Array[String] = ["progressao", "xp_ganho"]
	if int(r["niveis"]) > 0:
		ev.append("level_up")
	return ev

## Registra a entrada uma vez só. O atraso é o minuto efetivo da confirmação (ou da chegada,
## no presencial) menos o início do contrato; entrar antes ou exatamente no horário é pontual.
static func _entrar(s: GameState, chegada: int = -1) -> void:
	var j: Dictionary = s.trabalho["jornada"]
	if j.get("iniciou", false):
		return
	var momento := s.minuto if chegada < 0 else chegada
	j["local"] = "casa" if remoto(s) else "escritorio"
	j["entrada_minuto"] = momento
	j["atraso"] = maxi(0, momento - int(horario(s)["inicio"]))
	j["iniciou"] = true
	j.erase("entrada_adiada")
	if int(j["atraso"]) > 0:
		_confianca(s, -mini(12, ceili(int(j["atraso"]) / 15.0)))
		_nota(s, "Chegou %d min atrasado. O chefe já mandou um 'bom dia?'" % int(j["atraso"]))
	j["fase"] = "quadro" if s.trabalho.get("onboarding", false) else "onboarding"
	if int(j["atraso"]) > 0 or s.trabalho.get("daily_pendente", false):
		AgendaTrabalho.exigir_justificativa(s, str(j["fase"]))

static func atualizar(s: GameState) -> Array[String]:
	if s.emprego.is_empty():
		return []
	preparar(s)
	var j: Dictionary = s.trabalho["jornada"]
	var eventos: Array[String] = []
	if j.get("fase", "") == "trajeto" and s.minuto >= int(j.get("chegada", 0)):
		if j.get("volta", false):
			j["local"] = "casa"
			j["fase"] = "concluido"
			_nota(s, "Em casa. O trânsito fechou mais uma sprint.")
		elif s.minuto < int(horario(s)["inicio"]):
			j["local"] = "escritorio"
			j["fase"] = "aguardando"
		else:
			_entrar(s, int(j["chegada"]))
		eventos.append("trabalho_atualizado")
	if j.get("fase", "") == "aguardando" and s.minuto >= int(horario(s)["inicio"]):
		_entrar(s, int(horario(s)["inicio"]))
		eventos.append("trabalho_atualizado")
	eventos.append_array(AgendaTrabalho.atualizar(s))
	var status_daily := str(j.get("agenda_daily", {}).get("status", ""))
	if j.has("saldo_acao") and status_daily in ["concluida", "recusada", "faltou", "dispensada"] \
			and str(j.get("fase", "")) != "daily":
		eventos.append_array(_retomar_saldo(s))
	if j.get("fase", "") == "desafio" and j.get("desafio", {}).has("prazo") and s.minuto >= int(j["desafio"]["prazo"]):
		eventos.append_array(agir(s, "tempo_esgotado"))
	if dia_util(s) and s.minuto >= int(horario(s)["fim"]) and not j.get("fechada", false) and j.get("fase", "") != "trajeto":
		_fechar_dia(s)
		eventos.append("trabalho_atualizado")
	var sair := aviso_entrada(s)
	if dia_util(s) and s.minuto >= sair and s.minuto < int(horario(s)["fim"]) and not j.get("lembrete", false):
		j["lembrete"] = true
		eventos.append("hora_trabalho")
	return eventos

## Minuto em que a decisão de entrada é oferecida: remoto na abertura da janela de entrada,
## presencial com a antecedência do trajeto. Remoto não tem deslocamento.
static func aviso_entrada(s: GameState) -> int:
	var inicio := int(horario(s)["inicio"])
	return inicio - (JANELA_ENTRADA if remoto(s) else ANTECEDENCIA_PRESENCIAL)


## Decisão de entrada aberta: o relógio fica congelado (pausa automática "expediente")
## até o jogador entrar, sair para o trabalho ou escolher "Agora não".
static func decisao_entrada_pendente(s: GameState) -> bool:
	if s == null or s.emprego.is_empty() or not dia_util(s):
		return false
	var j: Dictionary = s.trabalho.get("jornada", {})
	if j.is_empty() or int(j.get("dia", 0)) != s.dia:
		return false
	return str(j.get("fase", "")) == "pronto" and not j.get("iniciou", false) and not j.get("fechada", false) \
		and not j.get("entrada_adiada", false) and s.minuto >= aviso_entrada(s) and s.minuto < int(horario(s)["fim"])


## Remoto pode iniciar da abertura da janela até o fim do expediente.
static func pode_iniciar(s: GameState) -> bool:
	if Progressao.gate_pendente(s):
		return false
	var j: Dictionary = s.trabalho.get("jornada", {})
	return dia_util(s) and remoto(s) and str(j.get("fase", "")) == "pronto" and not j.get("iniciou", false) \
		and s.minuto >= int(horario(s)["inicio"]) - JANELA_ENTRADA and s.minuto < int(horario(s)["fim"])


static func _fechar_dia(s: GameState) -> void:
	var t := s.trabalho
	var j: Dictionary = t["jornada"]
	if j.get("fechada", false):
		return
	var agenda: Dictionary = j.get("agenda_daily", {})
	if agenda.get("status", "") not in ["concluida", "dispensada", "recusada"]:
		s.trabalho["daily_pendente"] = true
		s.trabalho["daily_falta_dia"] = s.dia
		agenda["alerta"] = false
		agenda["status"] = "faltou"
	j["fechada"] = true
	if not j.get("iniciou", false):
		_confianca(s, -15)
		s.estresse = clampi(s.estresse + 4, 0, 100)
		s.humor = clampi(s.humor - 4, 0, 100)
	elif s.minuto < int(horario(s)["fim"]):
		_confianca(s, -5)
	var sprint: Dictionary = t["sprint"]
	sprint["decorridos"] = int(sprint["decorridos"]) + 1
	t["resumo"] = "%s · %d entrega(s), %d min de atraso. Confiança: %d/100." % [
		"Expediente encerrado" if j.get("iniciou", false) else "Falta registrada", int(j["entregas"]), int(j["atraso"]), int(t["confianca"])]
	if int(sprint["decorridos"]) >= int(sprint["dias"]) and QuadroSprint.eh_v2(sprint):
		var ind := QuadroSprint.indicadores(sprint)
		var cumprida := QuadroSprint.meta_cumprida(sprint)
		_confianca(s, 8 if cumprida else -8)
		Consequencias.avaliar_sprint(s, cumprida)
		t["resumo"] += "\nReview da sprint %d: %d de %d pontos (%d de retrabalho). %s" % [int(t["sprint_numero"]),
			int(ind["concluidos"]), int(ind["esforco"]), int(ind["retrabalho"]),
			"As features planejadas foram entregues." if cumprida else "Pendências voltam ao backlog da próxima sprint."]
		_nova_sprint(s, QuadroSprint.pendencias(sprint))
	elif int(sprint["decorridos"]) >= int(sprint["dias"]):
		var entregas := int(sprint["entregas"])
		var meta := int(sprint["dias"]) * 2
		_confianca(s, 8 if entregas >= meta else -8)
		Consequencias.avaliar_sprint(s, entregas >= meta)
		t["resumo"] += "\nReview da sprint %d: %d/%d entregas. %s" % [int(t["sprint_numero"]), entregas, meta,
			"A meta foi entregue. Vem outra." if entregas >= meta else "Pendências voltam ao backlog da próxima sprint."]
		var pendentes: Array[Dictionary] = []
		for tarefa in sprint["tarefas"]:
			if tarefa["etapa"] != "concluida":
				pendentes.append(tarefa.duplicate(true))
		_nova_sprint(s)
		# Reaproveita pendências dentro da capacidade, sem backlog infinito.
		for i in mini(pendentes.size(), s.trabalho["sprint"]["tarefas"].size()):
			pendentes[i]["id"] = i
			s.trabalho["sprint"]["tarefas"][i] = pendentes[i]
	t["historico"].append({"dia": s.dia, "texto": t["resumo"]})
	if t["historico"].size() > 30:
		t["historico"].pop_front()
	j.erase("desafio")
	j["fase"] = "retorno" if j.get("local", "casa") != "casa" else "concluido"
	t["ultimo_dia"] = s.dia

static func fechar_antes_de_dormir(s: GameState) -> void:
	if s.emprego.is_empty():
		return
	preparar(s)
	if dia_util(s):
		_fechar_dia(s)

static func pode_dormir(s: GameState) -> bool:
	var j: Dictionary = s.trabalho.get("jornada", {})
	return j.get("local", "casa") == "casa" and j.get("fase", "") != "trajeto"

static func viajar(s: GameState, modo: String, volta: bool = false) -> Array[String]:
	if Progressao.gate_pendente(s):
		return []
	preparar(s)
	if s.emprego.is_empty() or not dia_util(s):
		return []
	var j: Dictionary = s.trabalho["jornada"]
	if volta:
		if j["fase"] != "retorno":
			return []
	elif j["fase"] != "pronto" or remoto(s) or s.minuto >= int(horario(s)["fim"]):
		return []
	if not Transporte.pode_viajar(s, modo, volta):
		return []
	var tentativas := "tentativas_volta" if volta else "tentativas_ida"
	var tentativa := int(j.get(tentativas, 0))
	if modo == "app":
		j[tentativas] = tentativa + 1
		if Transporte.cancela(s, tentativa, volta):
			j["cancelamento_comprovado"] = true
			_nota(s, "Motorista cancelou após 20 min. Sem cobrança. Peça outro ou troque o transporte.")
			var eventos := _gastar(s, 20, 0, 5)
			eventos.append_array(["motorista_cancelou", "trabalho_atualizado"])
			return eventos
	var custo := Transporte.custo(s, modo, volta)
	if custo > 0:
		Banco.registrar(s, -custo, "%s · %s" % [Transporte.MODOS[modo]["nome"], "volta" if volta else ("combustível ida e volta" if Transporte.proprio(modo) else "ida")], "transporte")
	if not volta:
		j["transporte"] = modo
	j["volta"] = volta
	if volta:
		j["transporte_volta"] = modo
	j["fase"] = "trajeto"
	j["local"] = "rua"
	j["chegada"] = mini(GameClock.FIM_DIA, s.minuto + int(Transporte.MODOS[modo]["minutos"]))
	s.energia = maxi(0, s.energia - int(Transporte.MODOS[modo]["energia"]))
	_nota(s, "A caminho %s. Chegada prevista às %s." % ["de casa" if volta else "do trabalho", GameClock.formatar_hora(int(j["chegada"]))])
	return ["trabalho_atualizado", "banco_atualizado"]

static func desafio(s: GameState, id: int) -> Dictionary:
	if QuadroSprint.eh_v2(s.trabalho["sprint"]):
		return QuadroSprint.criar_desafio(s, id)
	return DesafiosTrabalho.criar(s, id, s.trabalho["sprint"]["tarefas"][id]["etapa"] == "revisao")

static func agir(s: GameState, acao: String, valor: int = 0) -> Array[String]:
	if s.emprego.is_empty():
		return []
	# Distribuição inicial pendente bloqueia o expediente: sem carreira, sem trabalho e sem XP.
	if Progressao.gate_pendente(s):
		return []
	preparar(s)
	if acao != "tempo_esgotado":
		atualizar(s)
	var eventos: Array[String] = []
	var t := s.trabalho
	var j: Dictionary = t["jornada"]
	var fase := str(j["fase"])
	if acao == "esperar" and fase in ["trajeto", "aguardando"]:
		var ate := int(j["chegada"]) if fase == "trajeto" else int(horario(s)["inicio"])
		eventos.append_array(_gastar(s, maxi(0, ate - s.minuto)))
		eventos.append("trabalho_atualizado")
		return eventos
	if not dia_util(s):
		return []
	if acao == "adiar_daily":
		return AgendaTrabalho.adiar(s)
	if acao == "recusar_daily":
		return AgendaTrabalho.recusar(s)
	if acao == "adiar_entrada":
		# "Agora não": o relógio volta a andar; entrar depois do início conta atraso real.
		if not decisao_entrada_pendente(s):
			return []
		j["entrada_adiada"] = true
		return ["trabalho_atualizado"]
	if acao == "esperar_daily" and fase == "quadro":
		var a: Dictionary = j["agenda_daily"]
		if a["status"] not in ["agendada", "adiada"]:
			return []
		eventos.append_array(_gastar(s, maxi(0, int(a["proxima"]) - s.minuto)))
		eventos.append("trabalho_atualizado")
		return eventos
	if acao == "entrar_daily" and AgendaTrabalho.pode_entrar(s):
		if not j.get("iniciou", false):
			_entrar(s)
		var retorno := str(j.get("retorno_justificativa", "quadro")) if j["fase"] == "justificativa" else str(j["fase"])
		j["retorno_daily"] = retorno
		j["agenda_daily"]["status"] = "em_andamento"
		j["agenda_daily"]["alerta"] = false
		if j["fase"] == "justificativa":
			j["retorno_justificativa"] = "daily"
		else:
			j["fase"] = "daily"
		return ["trabalho_atualizado"]
	if acao == "justificar" and fase == "justificativa" and valor in [0, 1, 2]:
		var comprovado: bool = j.get("cancelamento_comprovado", false)
		var bonus: int = 2 if valor == 0 else ((4 if comprovado else -3) if valor == 1 else -4)
		_confianca(s, bonus)
		s.estresse = clampi(s.estresse + (-3 if bonus > 0 else 4), 0, 100)
		t["daily_pendente"] = false
		j["justificou"] = true
		j["fase"] = str(j.get("retorno_justificativa", "quadro"))
		j.erase("retorno_justificativa")
		var resposta := "Assumiu o atraso e combinou um plano. O chefe valorizou a transparência." if valor == 0 else (("Cancelamento confirmado. O chefe aceitou o imprevisto." if comprovado else "Não há corrida cancelada. A desculpa não convenceu.") if valor == 1 else "Culpar o colega não entregou o ticket nem a desculpa.")
		_nota(s, "%s Confiança: %s%d." % [resposta, "+" if bonus > 0 else "", bonus])
		eventos.append_array(_gastar(s, 5))
		eventos.append("trabalho_atualizado")
		return eventos
	if acao == "home" and fase == "pronto" and not remoto(s) and int(t.get("pedido_dia", 0)) != s.dia and s.minuto < int(horario(s)["inicio"]):
		t["pedido_dia"] = s.dia
		var autorizado := posmod(s.semente + s.dia, 5) < 3
		if autorizado:
			t["home_dia"] = s.dia
		_nota(s, "Home office autorizado hoje. A VPN acredita na sua história." if autorizado else "Pedido negado. O chefe precisa ver sua cadeira ocupada.")
		return ["trabalho_atualizado"]
	if acao == "iniciar" and pode_iniciar(s):
		_entrar(s)
		return ["trabalho_atualizado"]
	if acao == "encerrar" and j.get("iniciou", false) and not j["fechada"]:
		_fechar_dia(s)
		return ["trabalho_atualizado"]
	if j["fechada"] or s.minuto >= int(horario(s)["fim"]):
		return []
	if acao == "onboarding" and fase == "onboarding" and valor in [0, 1, 2]:
		t["onboarding"] = true
		t["manual"] = valor == 0
		j["fase"] = "quadro"
		_confianca(s, 3 if valor == 0 else -3)
		_nota(s, "Acesso liberado. O manual ajuda a revisar: teste antes do deploy." if valor == 0 else "Pulou o manual. Agora todo erro é uma descoberta.")
		eventos.append_array(_gastar(s, 30 if valor != 2 else 5, 3))
	elif acao == "daily" and fase == "daily" and valor in [0, 1, 2]:
		j["daily"] = true
		j["agenda_daily"]["status"] = "concluida"
		j["agenda_daily"]["alerta"] = false
		j["fase"] = str(j.get("retorno_daily", "quadro"))
		j.erase("retorno_daily")
		# Lote 3: o minigame aberto antes da daily continua de onde parou; os 15 min da
		# reunião não comem o cronômetro nem o bloco de 90 min.
		if j["fase"] == "desafio" and j.has("desafio"):
			var aberto: Dictionary = j["desafio"]
			if aberto.has("prazo"):
				aberto["prazo"] = int(aberto["prazo"]) + DURACAO_DAILY
			if aberto.has("inicio"):
				aberto["inicio"] = int(aberto["inicio"]) + DURACAO_DAILY
		_confianca(s, -3 if valor == 2 else 2)
		j["ajuda"] = valor == 1
		_nota(s, str(colega(s)["fala"]) if valor == 1 else "Daily concluída. Os cinco minutinhos custaram quinze.")
		eventos.append_array(_gastar(s, DURACAO_DAILY, 2, 2 if valor == 2 else 0))
		eventos.append_array(_retomar_saldo(s))
	elif acao == "tarefa" and fase == "quadro":
		var tarefas: Array = t["sprint"]["tarefas"]
		if valor < 0 or valor >= tarefas.size() or tarefas[valor]["etapa"] == "concluida" or s.energia < 10 or AgendaTrabalho.bloqueia_bloco(s) or s.minuto > int(horario(s)["fim"]) - 90:
			return []
		var tarefa: Dictionary = tarefas[valor]
		j["desafio"] = desafio(s, valor)
		tarefa.erase("resultado_aplicado")
		if tarefa["etapa"] != "revisao":
			tarefa["etapa"] = "andamento"
		j["fase"] = "desafio"
	elif acao == "selecionar" and fase == "desafio":
		var d: Dictionary = j["desafio"]
		if valor < 0 or valor >= d["opcoes"].size() or d.get("eliminadas", []).has(valor):
			return []
		d["selecao"] = valor
	elif acao == "poder" and fase == "desafio":
		if not DesafiosTrabalho.poder(s, valor):
			return []
		if valor == 3:
			return agir(s, "responder", int(j["desafio"]["correta"]))
	elif acao in ["responder", "tempo_esgotado"] and fase == "desafio":
		var atual: Dictionary = j["desafio"]
		if acao == "tempo_esgotado":
			if not atual.has("prazo") or s.minuto < int(atual["prazo"]):
				return []
			valor = -1
		elif valor < 0 or valor >= atual["opcoes"].size() or atual.get("eliminadas", []).has(valor):
			return []
		if atual.has("prazo") and s.minuto >= int(atual["prazo"]):
			valor = -1
		if int(atual.get("inicio", s.minuto)) > int(horario(s)["fim"]) - 90:
			j.erase("desafio")
			j["fase"] = "quadro"
			_nota(s, "O horário acabou para este bloco. A tarefa continua na próxima jornada.")
			return ["trabalho_atualizado"]
		var d: Dictionary = j["desafio"]
		if d.get("aplicado", false):
			return []
		var tarefa: Dictionary = t["sprint"]["tarefas"][int(d["tarefa"])]
		if d.get("tipo", "") == "pipeline" and valor >= 0:
			d["fluxo"].append(str(d["opcoes"][valor]))
			d["qualidade"] = maxi(int(d["qualidade"]), 0 if valor == int(d["correta"]) else (1 if valor == int(d["parcial"]) else 2))
			if int(d["passo"]) < 2:
				d["passo"] = int(d["passo"]) + 1
				DesafiosTrabalho.preparar_pipeline(d)
				return ["trabalho_atualizado"]
			valor = int(d["correta"]) if int(d["qualidade"]) == 0 else (int(d["parcial"]) if int(d["qualidade"]) == 1 else posmod(int(d["correta"]) + 2, 4))
		var acertou := valor == int(d["correta"])
		var parcial := valor >= 0 and valor == int(d.get("parcial", -2))
		d["aplicado"] = true
		if QuadroSprint.eh_v2(t["sprint"]):
			# Expediente V2: um desafio decide o card. Correta conclui; parcial conclui com 2 bugs;
			# errada (ou tempo esgotado) não conclui e abre 10 bugs. Bugs viram card de retrabalho.
			var r := QuadroSprint.aplicar_resultado(s, int(d["tarefa"]), "correta" if acertou else ("parcial" if parcial else "errada"))
			if r["concluiu"] and str(tarefa.get("tipo", "atividade")) != "bug":
				Consequencias.registrar_entrega(s)
				j["entregas"] = int(j["entregas"]) + 1
				# Lote 3: XP é a única recompensa de progressão (50 por ponto, uma vez por atividade).
				eventos.append_array(_pagar_xp(s, tarefa))
			_confianca(s, 1 if acertou else (-1 if parcial else -2))
			s.humor = clampi(s.humor + (3 if acertou else (0 if parcial else -3)), 0, 100)
		elif acertou or parcial:
			if tarefa["etapa"] == "revisao" and acertou:
				Consequencias.registrar_entrega(s)
				tarefa["bug"] = false
				tarefa["etapa"] = "concluida"
				j["entregas"] = int(j["entregas"]) + 1
				t["sprint"]["entregas"] = int(t["sprint"]["entregas"]) + 1
			else:
				tarefa["etapa"] = "revisao"
			if parcial:
				tarefa["bug"] = true
			_confianca(s, 1 if acertou else -1)
			if acertou:
				s.humor = clampi(s.humor + 3, 0, 100)
		else:
			_confianca(s, -2)
			s.humor = clampi(s.humor - 3, 0, 100)
		if not QuadroSprint.eh_v2(t["sprint"]):
			tarefa["tentativas"] = int(tarefa["tentativas"]) + 1
		j["blocos"] = int(j["blocos"]) + 1
		j.erase("desafio")
		j["fase"] = "interrupcao" if int(j["blocos"]) == 2 and not j["interrupcao"] else "quadro"
		if QuadroSprint.eh_v2(t["sprint"]):
			_nota(s, ("Boa! Concluída sem bug. " if acertou else ("Concluída, mas abriu 2 bugs. " if parcial else ("Tempo esgotado: 10 bugs. " if valor == -1 else "Não concluiu e abriu 10 bugs. "))) + str(d["explicacao"]))
		else:
			_nota(s, ("Boa! " if acertou else ("Funciona, mas gerou bug. Corrija na revisão. " if parcial else ("Tempo esgotado. " if valor == -1 else "Retrabalho. "))) + str(d["explicacao"]))
		var custo := 14 - (4 if t.get("manual", false) else 0) - (int(colega(s)["ajuda"]) if j.get("ajuda", false) else 0)
		eventos.append_array(_gastar(s, mini(maxi(0, 90 - (s.minuto - int(d.get("inicio", s.minuto)))), int(horario(s)["fim"]) - s.minuto), custo, 1 if acertou else 6))
	elif acao == "interrupcao" and fase == "interrupcao" and valor in [0, 1, 2]:
		j["interrupcao"] = true
		j["fase"] = "quadro"
		_nota(s, ["Você ajudou o colega. A reunião ganhou ata e perdeu o mistério.", "Alinhou para depois. O foco sobreviveu.", "Ignorou o chamado. O colega mandou um 'oi sumido'."][valor])
		_confianca(s, [2, 1, -3][valor])
		eventos.append_array(_gastar(s, [30, 5, 0][valor], 2, [0, 1, 4][valor]))
	elif acao == "pausa" and fase == "quadro" and int(j["pausas"]) < 2:
		j["pausas"] = int(j["pausas"]) + 1
		s.humor = clampi(s.humor + 3, 0, 100)
		eventos.append_array(_gastar(s, 15, -15, -5))
		_nota(s, "Pausa feita. O café não resolve o legado, mas ajuda.")
	elif acao == "almoco" and fase == "quadro" and not j["almoco"]:
		j["almoco"] = true
		s.humor = clampi(s.humor + 5, 0, 100)
		eventos.append_array(_gastar(s, 60, -25, -8))
		_nota(s, "Almoço concluído. Uma hora sem mastigar requisito.")
	elif acao == "cumprir" and fase == "quadro":
		eventos.append_array(_gastar(s, int(horario(s)["fim"]) - s.minuto, 5, 2))
	else:
		return []
	eventos.append("trabalho_atualizado")
	return eventos
