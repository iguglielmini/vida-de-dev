extends "res://tests/caso_de_teste.gd"

func partida() -> GameState:
	var s := GameState.new()
	s.dia = 8 # Segunda-feira sem feriado.
	s.emprego = {"candidatura": "a", "contrato": "CLT remoto", "inicio_dia": 1}
	Trabalho.preparar(s)
	return s

func test_convoca_no_horario_sem_abrir_expediente() -> void:
	var s := partida()
	s.minuto = 584
	verdadeiro(not Trabalho.atualizar(s).has("daily_convocada"))
	s.minuto = 585
	verdadeiro(Trabalho.atualizar(s).has("daily_convocada"))
	verdadeiro(not Trabalho.atualizar(s).has("daily_convocada"), "não duplica aviso por frame")
	igual(s.trabalho["jornada"]["agenda_daily"]["chamadas"], 1)

func test_adiamento_e_save_chamam_apos_cinco_minutos() -> void:
	var s := partida()
	s.minuto = 585
	Trabalho.atualizar(s)
	Trabalho.agir(s, "adiar_daily")
	igual(s.trabalho["jornada"]["agenda_daily"]["proxima"], 590)
	verdadeiro(Trabalho.agir(s, "adiar_daily").is_empty())
	s = GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	Simulation.avancar_tempo(s, 4)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "adiada")
	verdadeiro(Simulation.avancar_tempo(s, 1).has("daily_convocada"))
	igual(s.trabalho["jornada"]["agenda_daily"]["chamadas"], 2)
	verdadeiro(Trabalho.agir(s, "adiar_daily").is_empty(), "adiar só uma vez por daily")
	igual(int(s.trabalho["jornada"]["agenda_daily"]["adiamentos"]), 1)

func test_perde_daily_e_precisa_explicar_ao_entrar() -> void:
	var s := partida()
	s.minuto = 615
	verdadeiro(Trabalho.atualizar(s).has("daily_perdida"))
	igual(s.trabalho["confianca"], 54)
	Trabalho.atualizar(s)
	igual(s.trabalho["confianca"], 54, "penalidade uma vez")
	Trabalho.agir(s, "iniciar")
	igual(s.trabalho["jornada"]["fase"], "justificativa")
	var antes := int(s.trabalho["confianca"])
	Trabalho.agir(s, "justificar", 0)
	igual(s.trabalho["confianca"], antes + 2)
	igual(s.trabalho["jornada"]["fase"], "onboarding")
	verdadeiro(Trabalho.agir(s, "justificar", 0).is_empty(), "não repete bônus")

func test_justificativas_dependem_dos_fatos() -> void:
	for comprovado in [true, false]:
		var s := partida()
		s.minuto = 560
		Trabalho.agir(s, "iniciar")
		s.trabalho["jornada"]["cancelamento_comprovado"] = comprovado
		var antes := int(s.trabalho["confianca"])
		Trabalho.agir(s, "justificar", 1)
		igual(s.trabalho["confianca"], antes + (4 if comprovado else -3))

func test_daily_nao_repete_recompensa_e_retorna_ao_onboarding() -> void:
	var s := partida()
	s.minuto = 585
	Trabalho.atualizar(s)
	Trabalho.agir(s, "entrar_daily")
	igual(s.trabalho["jornada"]["fase"], "justificativa", "entrada atrasada exige conversa")
	Trabalho.agir(s, "justificar", 0)
	igual(s.trabalho["jornada"]["fase"], "daily")
	Trabalho.agir(s, "daily", 1)
	igual(s.trabalho["jornada"]["fase"], "onboarding")
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "concluida")
	verdadeiro(Trabalho.agir(s, "daily", 1).is_empty())
	Simulation.avancar_tempo(s, 60)
	verdadeiro(not s.trabalho.get("daily_pendente", false))

func test_folga_nao_convoca_e_transito_nao_entra() -> void:
	var s := partida()
	s.dia = 6
	s.minuto = 585
	verdadeiro(not Trabalho.atualizar(s).has("daily_convocada"))
	s.dia = 8
	s.emprego["contrato"] = "CLT presencial"
	s.minuto = 530
	Trabalho.viajar(s, "onibus")
	s.minuto = 585
	Trabalho.atualizar(s)
	verdadeiro(not AgendaTrabalho.pode_entrar(s))
	verdadeiro(Trabalho.agir(s, "entrar_daily").is_empty())

func test_salto_no_relogio_nao_dispara_convite_vencido() -> void:
	var s := partida()
	var eventos := Simulation.avancar_tempo(s, 240)
	verdadeiro(eventos.has("daily_perdida"))
	verdadeiro(not eventos.has("daily_convocada"))
	verdadeiro(not s.trabalho["jornada"]["agenda_daily"]["alerta"])

func test_migracao_v8_preserva_tarefa_e_dispensa_daily_antiga() -> void:
	var s := partida()
	s.trabalho["jornada"]["fase"] = "desafio"
	s.trabalho["jornada"]["desafio"] = {"tarefa": 0, "correta": 2}
	var d := s.to_dict()
	d["schema_version"] = 8
	d["minuto"] = 900
	var salvo := GameState.from_dict(d)
	igual(salvo.trabalho["jornada"]["fase"], "desafio")
	igual(salvo.trabalho["jornada"]["desafio"]["correta"], 2)
	Trabalho.atualizar(salvo)
	igual(salvo.trabalho["confianca"], 60)
	igual(salvo.trabalho["jornada"]["agenda_daily"]["status"], "dispensada")

func test_migracao_sem_jornada_tambem_nao_pune_retroativamente() -> void:
	var d := partida().to_dict()
	d["schema_version"] = 8
	d["trabalho"] = {}
	d["minuto"] = 900
	var s := GameState.from_dict(d)
	Trabalho.atualizar(s)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "dispensada")
	igual(s.trabalho["confianca"], 60)
	Simulation.dormir(s)
	Trabalho.preparar(s)
	igual(s.trabalho["jornada"]["agenda_daily"]["status"], "agendada")

func test_daily_respeita_escala_das_oito_sem_confundir_dezessete() -> void:
	var s := partida()
	s.trabalho = {}
	s.emprego["escala"] = "Seg a sex, 8h às 17h"
	Trabalho.preparar(s)
	igual(Trabalho.horario(s)["inicio"], 480)
	igual(s.trabalho["jornada"]["agenda_daily"]["hora"], 525)

func test_ausencia_no_dia_anterior_pede_conversa_no_proximo_expediente() -> void:
	var s := partida()
	Simulation.dormir(s)
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	igual(s.trabalho["jornada"]["fase"], "justificativa")
	Trabalho.agir(s, "justificar", 2)
	verdadeiro(not s.trabalho["daily_pendente"])
	igual(s.trabalho["jornada"]["fase"], "onboarding")
