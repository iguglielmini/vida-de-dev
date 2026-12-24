extends "res://tests/caso_de_teste.gd"
## Expediente V2, lote 1 (ADR 0025): pontualidade. Janela de entrada de 30 minutos de jogo
## antes do início; entrar na janela ou exatamente no horário não é atraso.

func partida(contrato: String = "CLT remoto", escala: String = "Seg a sex, 9h às 18h") -> GameState:
	var s := Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	s.dia = 8 # segunda-feira sem feriado
	s.emprego = {"candidatura": "emprego1", "empresa": "Firma do Café", "contrato": contrato,
		"escala": escala, "inicio_dia": 1, "salario": 270000, "pagamento": "clt", "chefe": ""}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	Trabalho.preparar(s)
	return s


func jornada(s: GameState) -> Dictionary:
	return s.trabalho["jornada"]


func test_janela_de_30_minutos_de_jogo() -> void:
	igual(Trabalho.JANELA_ENTRADA, 30, "30 minutos de jogo")
	var s := partida()
	s.minuto = 509
	verdadeiro(not Trabalho.pode_iniciar(s), "08:29 ainda fora da janela")
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty(), "não entra antes da janela")
	s.minuto = 510
	verdadeiro(Trabalho.pode_iniciar(s), "08:30 abre a janela")


func test_entrada_antecipada_pontual_e_atrasada() -> void:
	for caso in [[510, 0, "antecipada 08:30"], [539, 0, "antecipada 08:59"], [540, 0, "pontual 09:00"], [541, 1, "atrasada 09:01"], [575, 35, "atrasada 09:35"]]:
		var s := partida()
		var confianca := int(s.trabalho.get("confianca", 60))
		s.minuto = int(caso[0])
		verdadeiro(not Trabalho.agir(s, "iniciar").is_empty(), str(caso[2]) + ": entra")
		igual(int(jornada(s)["atraso"]), int(caso[1]), str(caso[2]) + ": atraso")
		igual(int(jornada(s)["entrada_minuto"]), int(caso[0]), str(caso[2]) + ": registra o minuto efetivo")
		if int(caso[1]) == 0:
			igual(int(s.trabalho["confianca"]), confianca, str(caso[2]) + ": sem penalidade")
			verdadeiro(str(jornada(s)["fase"]) != "justificativa", str(caso[2]) + ": sem conversa de atraso")
		else:
			verdadeiro(int(s.trabalho["confianca"]) < confianca, str(caso[2]) + ": penalidade só com atraso real")
			igual(str(jornada(s)["fase"]), "justificativa", str(caso[2]) + ": pede justificativa")


func test_entrada_nao_duplica_registro_nem_penalidade() -> void:
	var s := partida()
	s.minuto = 560
	Trabalho.agir(s, "iniciar")
	var confianca := int(s.trabalho["confianca"])
	var minuto := int(jornada(s)["entrada_minuto"])
	s.minuto = 600
	Trabalho._entrar(s)
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty(), "segunda entrada recusada")
	igual(int(s.trabalho["confianca"]), confianca, "penalidade uma vez")
	igual(int(jornada(s)["entrada_minuto"]), minuto, "registro de entrada intacto")
	igual(int(jornada(s)["atraso"]), 20)


func test_remoto_sem_deslocamento_e_aviso_na_janela() -> void:
	var s := partida()
	igual(Trabalho.aviso_entrada(s), 510, "remoto: aviso na abertura da janela")
	s.minuto = 505
	var eventos := Trabalho.atualizar(s)
	verdadeiro(not eventos.has("hora_trabalho"), "antes da janela não chama")
	verdadeiro(not Trabalho.decisao_entrada_pendente(s))
	s.minuto = 510
	eventos = Trabalho.atualizar(s)
	verdadeiro(eventos.has("hora_trabalho"), "08:30 chama")
	verdadeiro(Trabalho.decisao_entrada_pendente(s), "decisão aberta congela o relógio")
	Trabalho.agir(s, "iniciar")
	igual(str(jornada(s)["local"]), "casa", "remoto fica em casa")
	verdadeiro(not jornada(s).has("chegada"), "remoto não tem trajeto")
	verdadeiro(not Trabalho.decisao_entrada_pendente(s), "decisão fecha ao entrar")


func test_presencial_aguarda_no_escritorio_sem_atraso() -> void:
	var s := partida("CLT presencial")
	igual(Trabalho.aviso_entrada(s), 420, "presencial: aviso com antecedência do trajeto")
	s.minuto = 420
	Trabalho.atualizar(s)
	verdadeiro(Trabalho.decisao_entrada_pendente(s), "decisão de saída aberta")
	verdadeiro(Trabalho.agir(s, "iniciar").is_empty(), "presencial não inicia sem trajeto")
	Trabalho.viajar(s, "carro" if s.veiculos.has("carro") else "onibus")
	verdadeiro(not Trabalho.decisao_entrada_pendente(s), "decisão fecha ao sair")
	s.minuto = int(jornada(s)["chegada"])
	Trabalho.atualizar(s)
	if s.minuto < 540:
		igual(str(jornada(s)["fase"]), "aguardando")
		s.minuto = 540
		Trabalho.atualizar(s)
	igual(int(jornada(s)["atraso"]), 0, "chegou no horário: sem atraso")


func test_agora_nao_libera_o_relogio_e_atraso_depois_e_real() -> void:
	var s := partida()
	s.minuto = 515
	Trabalho.atualizar(s)
	verdadeiro(Trabalho.decisao_entrada_pendente(s))
	verdadeiro(not Trabalho.agir(s, "adiar_entrada").is_empty(), "Agora não")
	verdadeiro(not Trabalho.decisao_entrada_pendente(s), "relógio liberado")
	verdadeiro(Trabalho.agir(s, "adiar_entrada").is_empty(), "adiar só uma vez")
	s.minuto = 550
	Trabalho.agir(s, "iniciar")
	igual(int(jornada(s)["atraso"]), 10, "atraso real depois do adiamento")


func test_folga_e_fim_do_expediente_sem_decisao() -> void:
	var s := partida()
	s.dia = 13 # sábado
	Trabalho.preparar(s)
	s.minuto = 520
	verdadeiro(not Trabalho.decisao_entrada_pendente(s), "folga não congela")
	var u := partida()
	u.minuto = 1080
	verdadeiro(not Trabalho.decisao_entrada_pendente(u), "depois do fim não congela")


func test_save_preserva_entrada_e_decisao() -> void:
	var s := partida()
	s.minuto = 520
	Trabalho.atualizar(s)
	var lido := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	verdadeiro(Trabalho.decisao_entrada_pendente(lido), "decisão pendente volta do save")
	Trabalho.agir(lido, "iniciar")
	var de_novo := GameState.from_dict(JSON.parse_string(JSON.stringify(lido.to_dict())))
	igual(int(de_novo.trabalho["jornada"]["entrada_minuto"]), 520)
	igual(int(de_novo.trabalho["jornada"]["atraso"]), 0)
	verdadeiro(Trabalho.agir(de_novo, "iniciar").is_empty(), "carregar não permite nova entrada")
