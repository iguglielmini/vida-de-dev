extends "res://tests/caso_de_teste.gd"

func partida(contrato: String = "CLT remoto", escala: String = "Seg a sex, 9h às 18h") -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	s.dia = 8 # Segunda-feira sem feriado.
	s.emprego = {"candidatura": "emprego1", "empresa": "Firma do Café", "contrato": contrato,
		"escala": escala, "inicio_dia": 1, "salario": 270000, "pagamento": "clt", "chefe": ""}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	Trabalho.preparar(s)
	return s

func iniciar(s: GameState) -> void:
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	if s.trabalho["jornada"]["fase"] == "justificativa":
		Trabalho.agir(s, "justificar", 0)
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 1)

func resolver(s: GameState, id: int, certo: bool = true) -> void:
	Trabalho.agir(s, "tarefa", id)
	var d: Dictionary = s.trabalho["jornada"].get("desafio", {})
	verdadeiro(not d.is_empty(), "abre um desafio")
	if not d.is_empty():
		Trabalho.agir(s, "responder", int(d["correta"]) if certo else (int(d["correta"]) + 2) % 4)

func test_home_office_do_onboarding_ao_resumo() -> void:
	var s := partida()
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty(), "não começa antes das 9")
	iniciar(s)
	igual(s.trabalho["jornada"]["fase"], "quadro")
	verdadeiro(s.trabalho["manual"])
	resolver(s, 0)
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "concluida", "Expediente V2: correta conclui")
	resolver(s, 2)
	igual(s.trabalho["jornada"]["fase"], "interrupcao")
	Trabalho.agir(s, "interrupcao", 1)
	Trabalho.agir(s, "almoco")
	resolver(s, 1)
	resolver(s, 3)
	Trabalho.agir(s, "cumprir")
	igual(s.minuto, 1080)
	igual(s.trabalho["jornada"]["fase"], "concluido")
	igual(s.trabalho["sprint"]["entregas"], 4)
	igual(s.trabalho["historico"].size(), 1)
	verdadeiro(Trabalho.agir(s, "encerrar").is_empty(), "não encerra duas vezes")
	Simulation.dormir(s)
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	igual(s.trabalho["jornada"]["fase"], "quadro", "onboarding só uma vez")

func test_onibus_duas_horas_ida_e_volta_com_cobranca() -> void:
	var s := partida("CLT presencial")
	var saldo := s.saldo
	var tarifa := Transporte.custo(s, "onibus")
	Trabalho.viajar(s, "onibus")
	igual(s.trabalho["jornada"]["chegada"], 540)
	igual(s.saldo, saldo - tarifa)
	verdadeiro(not Trabalho.pode_dormir(s))
	igual(Simulation.dormir(s), [], "não teletransporta dormindo")
	Trabalho.agir(s, "esperar")
	igual(s.minuto, 540)
	igual(s.trabalho["jornada"]["atraso"], 0)
	igual(s.trabalho["jornada"]["local"], "escritorio")
	Simulation.avancar_tempo(s, 540)
	igual(s.trabalho["jornada"]["fase"], "retorno")
	Trabalho.viajar(s, "onibus", true)
	Trabalho.agir(s, "esperar")
	igual(s.minuto, 1200)
	igual(s.saldo, saldo - 2 * tarifa)
	verdadeiro(Trabalho.pode_dormir(s))

func test_app_cancela_sem_cobrar_e_segunda_corrida_chega_atrasada() -> void:
	var s := partida("PJ presencial")
	for semente in 100:
		s.semente = semente
		if Transporte.cancela(s, 0, false):
			break
	s.minuto = 480
	var saldo := s.saldo
	var eventos := Trabalho.viajar(s, "app")
	verdadeiro(eventos.has("motorista_cancelou"))
	igual(s.saldo, saldo)
	igual(s.minuto, 500)
	igual(s.trabalho["jornada"]["fase"], "pronto")
	var salvo := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	Trabalho.viajar(salvo, "app")
	Trabalho.agir(salvo, "esperar")
	igual(salvo.minuto, 560)
	igual(salvo.trabalho["jornada"]["atraso"], 20)
	igual(salvo.saldo, saldo - Transporte.custo(salvo, "app"))
	verdadeiro(int(salvo.trabalho["confianca"]) < 60)

func test_bicicleta_exige_compra_e_cansa_nos_dois_trechos() -> void:
	var s := partida("PJ presencial")
	verdadeiro(Trabalho.viajar(s, "bicicleta").is_empty())
	var preco := Transporte.preco(s, "bicicleta")
	var saldo := s.saldo
	verdadeiro(not Transporte.comprar(s, "bicicleta").is_empty())
	igual(s.saldo, saldo - preco)
	verdadeiro(Transporte.comprar(s, "bicicleta").is_empty())
	Trabalho.viajar(s, "bicicleta")
	igual(s.energia, 75)
	Trabalho.agir(s, "esperar")
	igual(s.trabalho["jornada"]["fase"], "aguardando")
	Trabalho.agir(s, "esperar")
	Simulation.avancar_tempo(s, 540)
	Trabalho.viajar(s, "bicicleta", true)
	Trabalho.agir(s, "esperar")
	igual(s.energia, 50)
	igual(s.saldo, saldo - preco)

func test_carro_moto_reservam_combustivel_e_nao_duplica_viagem() -> void:
	for modo in ["carro", "moto"]:
		var s := partida("CLT presencial")
		s.saldo = 10000000
		Transporte.comprar(s, modo)
		var saldo := s.saldo
		Trabalho.viajar(s, modo)
		var depois := s.saldo
		igual(depois, saldo - Transporte.custo(s, modo))
		verdadeiro(Trabalho.viajar(s, modo).is_empty())
		Trabalho.agir(s, "esperar")
		Trabalho.agir(s, "esperar")
		Simulation.avancar_tempo(s, 540)
		verdadeiro(not Transporte.pode_viajar(s, "app", true), "não abandona veículo no escritório")
		s.saldo = 0
		verdadeiro(not Trabalho.viajar(s, modo, true).is_empty(), "volta já abastecida")
		Trabalho.agir(s, "esperar")
		igual(s.saldo, 0)

func test_retorno_sem_dinheiro_tem_caminhada() -> void:
	var s := partida("CLT presencial")
	Trabalho.viajar(s, "onibus")
	Trabalho.agir(s, "esperar")
	Simulation.avancar_tempo(s, 540)
	s.saldo = 0
	verdadeiro(Trabalho.viajar(s, "onibus", true).is_empty())
	verdadeiro(not Trabalho.viajar(s, "pe", true).is_empty())
	Trabalho.agir(s, "esperar")
	igual(s.minuto, 1260)
	verdadeiro(Trabalho.pode_dormir(s))

func test_escala_cedo_acorda_com_tempo_para_onibus() -> void:
	var s := partida("CLT presencial", "Seg a sex, 7h às 16h")
	Simulation.dormir(s)
	igual(s.minuto, 300, "acorda às 5h")
	Trabalho.viajar(s, "onibus")
	Trabalho.agir(s, "esperar")
	igual(s.minuto, 420)
	igual(s.trabalho["jornada"]["atraso"], 0)

func test_hibrido_folgas_e_inicio_do_contrato() -> void:
	var s := partida("CLT híbrido")
	verdadeiro(not Trabalho.remoto(s))
	s.dia = 2
	verdadeiro(Trabalho.remoto(s))
	s.dia = 6
	verdadeiro(not Trabalho.dia_util(s))
	verdadeiro(Trabalho.viajar(s, "onibus").is_empty())
	s.dia = 1
	s.emprego["inicio_dia"] = 10
	verdadeiro(not Trabalho.dia_util(s))
	s.minuto = 540
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty())

func test_home_excepcional_uma_tentativa_por_dia() -> void:
	var s := partida("CLT presencial")
	s.semente = 3
	Trabalho.agir(s, "home")
	verdadeiro(Trabalho.remoto(s))
	verdadeiro(Trabalho.agir(s, "home").is_empty())
	Simulation.dormir(s)
	verdadeiro(not Trabalho.remoto(s))

func test_falta_e_saida_antecipada_uma_vez_por_dia() -> void:
	var s := partida()
	Simulation.avancar_tempo(s, 700)
	igual(s.trabalho["confianca"], 39)
	Simulation.dormir(s)
	igual(s.trabalho["confianca"], 39)
	igual(s.trabalho["sprint"]["decorridos"], 1)
	iniciar(s)
	var antes := int(s.trabalho["confianca"])
	Trabalho.agir(s, "encerrar")
	igual(s.trabalho["confianca"], antes - 5)

func test_erro_retrabalho_pausa_e_limites() -> void:
	var s := partida()
	iniciar(s)
	resolver(s, 0, false)
	igual(s.trabalho["sprint"]["tarefas"][0]["etapa"], "andamento")
	igual(s.trabalho["sprint"]["entregas"], 0)
	s.energia = 5
	verdadeiro(Trabalho.agir(s, "tarefa", 0).is_empty())
	Trabalho.agir(s, "pausa")
	igual(s.energia, 20)
	Trabalho.agir(s, "pausa")
	verdadeiro(Trabalho.agir(s, "pausa").is_empty())
	verdadeiro(Trabalho.agir(s, "tarefa", -1).is_empty())
	verdadeiro(Trabalho.agir(s, "responder", 99).is_empty())
	s.minuto = 1070
	verdadeiro(Trabalho.agir(s, "tarefa", 0).is_empty(), "não faz 90 min em 10 min")

func test_save_reabre_desafio_e_preserva_inteiros() -> void:
	var s := partida()
	iniciar(s)
	Trabalho.agir(s, "tarefa", 0)
	var salvo := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(salvo.trabalho, s.trabalho)
	verdadeiro(salvo.trabalho["jornada"]["dia"] is int)
	var d: Dictionary = salvo.trabalho["jornada"]["desafio"]
	Trabalho.agir(salvo, "responder", int(d["correta"]))
	igual(salvo.trabalho["sprint"]["tarefas"][0]["etapa"], "concluida")

func test_sprint_usa_dias_uteis_e_fecha_com_review() -> void:
	var s := partida()
	var dias := int(s.trabalho["sprint"]["dias"])
	igual(dias, 10, "Expediente V2: sprint de 10 dias úteis")
	for i in 23:
		if int(s.trabalho["sprint_numero"]) > 1:
			break
		Simulation.dormir(s)
	igual(s.trabalho["sprint_numero"], 2)
	igual(s.trabalho["historico"].size(), dias)
	verdadeiro(str(s.trabalho["resumo"]).contains("Review da sprint"))

func test_troca_de_emprego_reinicia_onboarding_preserva_bens() -> void:
	var s := partida()
	iniciar(s)
	Transporte.comprar(s, "bicicleta")
	s.emprego["candidatura"] = "novo"
	Trabalho.preparar(s)
	verdadeiro(not s.trabalho["onboarding"])
	verdadeiro(s.veiculos.has("bicicleta"))

func test_migracao_v7_nao_cobra_falta_retroativa() -> void:
	var s := partida()
	var dados := s.to_dict()
	dados["schema_version"] = 7
	dados["minuto"] = 1380
	var migrado := GameState.from_dict(dados)
	igual(migrado.saldo, s.saldo)
	verdadeiro(migrado.trabalho.is_empty())
	verdadeiro(migrado.veiculos.is_empty())
	Trabalho.atualizar(migrado)
	verdadeiro(not Trabalho.dia_util(migrado))
	Simulation.dormir(migrado)
	verdadeiro(Trabalho.dia_util(migrado))
	igual(migrado.trabalho["confianca"], 60)


func test_chegada_no_horario_independe_do_tamanho_do_passo_do_relogio() -> void:
	var s := partida("CLT presencial")
	Trabalho.viajar(s, "onibus")
	Simulation.avancar_tempo(s, 123)
	igual(s.trabalho["jornada"]["atraso"], 0, "chegou às 9, mesmo processando às 9:03")
	s = partida("CLT presencial")
	s.veiculos.append("bicicleta")
	Trabalho.viajar(s, "bicicleta")
	Simulation.avancar_tempo(s, 90)
	Simulation.avancar_tempo(s, 35)
	igual(s.trabalho["jornada"]["atraso"], 0, "quem já esperava no escritório não atrasa")
