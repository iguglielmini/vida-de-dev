class_name AgendaTrabalho
extends RefCounted
## Compromisso diário persistente. Minutos são do jogo, não segundos reais.
const ADIAMENTO := 5
const JANELA := 30
## Adiar 5 minutos vale uma vez por daily. A segunda chamada só aceita entrar ou recusar.
const MAX_ADIAMENTOS := 1

static func preparar(s: GameState) -> void:
	var j: Dictionary = s.trabalho.get("jornada", {})
	if j.is_empty():
		return
	if not j.has("agenda_daily"):
		var hora := int(Trabalho.horario(s)["inicio"]) + 45
		j["agenda_daily"] = {"hora": hora, "limite": hora + JANELA, "proxima": hora,
			"status": "concluida" if j.get("daily", false) else ("dispensada" if s.dia < int(s.emprego.get("daily_inicio_dia", 1)) else "agendada"), "alerta": false, "chamadas": 0, "adiamentos": 0}

static func exigir_justificativa(s: GameState, retorno: String) -> void:
	var j: Dictionary = s.trabalho["jornada"]
	if j.get("fase", "") != "justificativa":
		j["retorno_justificativa"] = retorno
	j["fase"] = "justificativa"
	j["justificou"] = false

static func atualizar(s: GameState) -> Array[String]:
	preparar(s)
	if not Trabalho.dia_util(s):
		return []
	var j: Dictionary = s.trabalho["jornada"]
	var a: Dictionary = j["agenda_daily"]
	if a["status"] in ["concluida", "em_andamento", "dispensada", "faltou", "recusada"] or j.get("fechada", false):
		return []
	if s.minuto >= int(a["limite"]):
		a["status"] = "faltou"
		a["alerta"] = false
		s.trabalho["daily_pendente"] = true
		s.trabalho["daily_falta_dia"] = s.dia
		s.trabalho["confianca"] = maxi(0, int(s.trabalho.get("confianca", 60)) - 6)
		if j.get("iniciou", false):
			exigir_justificativa(s, str(j["fase"]))
		return ["daily_perdida", "trabalho_atualizado"]
	if s.minuto >= int(a["proxima"]) and not a["alerta"]:
		a["status"] = "convocada"
		a["alerta"] = true
		a["chamadas"] = int(a["chamadas"]) + 1
		return ["daily_convocada", "trabalho_atualizado"]
	return []

static func pode_entrar(s: GameState) -> bool:
	var j: Dictionary = s.trabalho.get("jornada", {})
	var a: Dictionary = j.get("agenda_daily", {})
	return Trabalho.dia_util(s) and a.get("status", "") in ["convocada", "adiada"] and s.minuto >= int(a.get("hora", 0)) and s.minuto < int(a.get("limite", 0)) and not j.get("fechada", false) and (j.get("local", "casa") == "escritorio" or (Trabalho.remoto(s) and j.get("local", "casa") == "casa"))

static func pode_adiar(s: GameState) -> bool:
	var a: Dictionary = s.trabalho.get("jornada", {}).get("agenda_daily", {})
	return a.get("status", "") == "convocada" and bool(a.get("alerta", false)) \
		and s.minuto < int(a.get("limite", 0)) and int(a.get("adiamentos", 0)) < MAX_ADIAMENTOS


static func adiar(s: GameState) -> Array[String]:
	if not pode_adiar(s):
		return []
	var a: Dictionary = s.trabalho["jornada"]["agenda_daily"]
	a["status"] = "adiada"
	a["alerta"] = false
	a["proxima"] = s.minuto + ADIAMENTO
	a["adiamentos"] = int(a.get("adiamentos", 0)) + 1
	return ["trabalho_atualizado"]

## "Não participar": avisar que não vai é melhor que sumir. Custa menos confiança que a falta
## e não pede justificativa no próximo expediente. Vale só com a chamada aberta.
const CUSTO_RECUSA := 3

static func recusar(s: GameState) -> Array[String]:
	var j: Dictionary = s.trabalho.get("jornada", {})
	var a: Dictionary = j.get("agenda_daily", {})
	if a.get("status", "") != "convocada" or not a.get("alerta", false) or s.minuto >= int(a.get("limite", 0)):
		return []
	a["status"] = "recusada"
	a["alerta"] = false
	s.trabalho["confianca"] = maxi(0, int(s.trabalho.get("confianca", 60)) - CUSTO_RECUSA)
	s.trabalho["aviso"] = "Você avisou que não ia à daily. O chefe respondeu com um 'ok.' (com ponto final)."
	return ["trabalho_atualizado"]

static func bloqueia_bloco(s: GameState) -> bool:
	var a: Dictionary = s.trabalho.get("jornada", {}).get("agenda_daily", {})
	return a.get("status", "") in ["agendada", "convocada", "adiada"] and s.minuto + 90 >= int(a.get("hora", 0))

static func descricao(s: GameState) -> String:
	if s.emprego.is_empty():
		return "Sem contrato: nenhuma daily agendada."
	if not Trabalho.dia_util(s):
		var inicio := maxi(int(s.emprego.get("inicio_dia", 1)), int(s.emprego.get("trabalho_inicio_dia", 1)))
		return "Expediente liberado a partir de %s." % GameClock.formatar_data(inicio) if s.dia < inicio else (("Feriado: %s. Sem expediente nem daily." % Feriados.nome(s.dia, Feriados.pais(s))) if not Feriados.nome(s.dia, Feriados.pais(s)).is_empty() else "Folga hoje: nenhuma daily.")
	var a: Dictionary = s.trabalho.get("jornada", {}).get("agenda_daily", {})
	var nomes := {"agendada": "agendada", "convocada": "chefe chamando", "adiada": "adiada", "em_andamento": "em andamento", "concluida": "concluída", "faltou": "ausência registrada", "recusada": "você avisou que não ia", "dispensada": "dispensada hoje (save atualizado)"}
	var texto := "Daily · %s · %s" % [GameClock.formatar_hora(int(a.get("hora", int(Trabalho.horario(s)["inicio"]) + 45))), nomes.get(a.get("status", "agendada"), "agendada")]
	if a.get("status", "") == "adiada":
		texto += "\nNova chamada às %s." % GameClock.formatar_hora(int(a["proxima"]))
	return texto
