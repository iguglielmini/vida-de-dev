extends "res://tests/caso_de_teste.gd"


func test_todas_as_racas_tem_efeito_de_pet() -> void:
	for tipo in Catalogo.RACAS:
		for r in Catalogo.RACAS[tipo]:
			verdadeiro(Consequencias.EFEITOS_PET.has(r["id"]), "raça %s tem efeito" % r["id"])
	var com_pet := Simulation.nova_partida({"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": "Bolinha"}, "semente": 10})
	var sem_pet := Simulation.nova_partida({"pet": {}, "semente": 10})
	com_pet.humor = 50
	sem_pet.humor = 50
	com_pet.estresse = 30
	sem_pet.estresse = 30
	Simulation.dormir(com_pet)
	Simulation.dormir(sem_pet)
	verdadeiro(com_pet.humor > sem_pet.humor, "pet aumenta humor ao dormir")
	verdadeiro(com_pet.estresse < sem_pet.estresse, "pet ajuda a reduzir estresse")
	var com_persa := Simulation.nova_partida({"pet": {"tipo": "gato", "raca": "persa", "nome": "Duque"}, "semente": 10})
	Simulation.dormir(com_persa)
	igual(com_persa.energia, Simulation.ENERGIA_AO_ACORDAR - 5, "persa consome energia diária de escovação")


func test_sono_bom_vs_apagar_e_alivio_de_conta_paga() -> void:
	var s := Simulation.nova_partida({"semente": 7})
	s.estresse = 40
	s.humor = 60
	s.minuto = GameClock.FIM_DIA
	Simulation.dormir(s)
	verdadeiro(s.estresse > 40, "apagar às 23h aumenta estresse")
	verdadeiro(s.humor < 60, "apagar às 23h derruba humor")
	var estresse_antes := s.estresse
	var humor_antes := s.humor
	Banco.pagar_conta(s, "aluguel:30")
	igual(s.estresse, estresse_antes - 3, "pagar boleto alivia estresse")
	igual(s.humor, humor_antes + 2, "pagar boleto melhora humor")


func test_autocuidado_uma_vez_por_dia_custo_e_terapia() -> void:
	var s := Simulation.nova_partida({"pet": {"tipo": "gato", "raca": "laranja", "nome": "Bug"}, "semente": 11})
	s.estresse = 80
	s.humor = 40
	s.saude["dias_burnout"] = 2
	s.saude["dias_avc"] = 1
	var saldo := s.saldo
	var min_antes := s.minuto
	var custo_terapia := Consequencias.custo_cuidado(s, "terapia")
	verdadeiro(not Consequencias.cuidar(s, "terapia").is_empty(), "terapia funciona")
	igual(s.saldo, saldo - custo_terapia, "terapia debita custo da região")
	igual(s.minuto, min_antes + 60, "terapia consome 60 min")
	igual(s.estresse, 55, "terapia reduz 25 de estresse")
	igual(s.humor, 54, "terapia aumenta 14 de humor")
	igual(int(s.saude["dias_burnout"]), 1, "terapia reduz contador de burnout")
	igual(int(s.saude["dias_avc"]), 0, "terapia reduz contador de AVC")
	verdadeiro(Consequencias.cuidar(s, "terapia").is_empty(), "não repete no mesmo dia")
	verdadeiro(not Consequencias.cuidar(s, "pet").is_empty(), "pode cuidar do pet no mesmo dia")
	# Em trânsito / fora de casa não permite autocuidado.
	s.trabalho = {"jornada": {"local": "rua", "fase": "trajeto"}}
	verdadeiro(Consequencias.cuidar(s, "caminhada").is_empty(), "bloqueia fora de casa")


func test_inadimplencia_avisa_e_causa_falencia() -> void:
	var s := Simulation.nova_partida({"origem": "autodidata", "semente": 12})
	s.dia = 36
	var eventos := Simulation.dormir(s)
	igual(s.dia, 37)
	verdadeiro(eventos.has("aviso_falencia"), "avisa aos 7 dias de atraso")
	verdadeiro(not Consequencias.encerrado(s), "ainda não faliu aos 7 dias")
	# Não repete aviso da mesma conta no dia seguinte.
	verdadeiro(not Simulation.dormir(s).has("aviso_falencia"), "aviso único por conta")
	s.dia = 44
	eventos = Simulation.dormir(s)
	verdadeiro(eventos.has("fim_de_jogo"), "faliu aos 15 dias de atraso")
	igual(s.fim_de_jogo["tipo"], "falencia")
	igual(Simulation.avancar_tempo(s, 30), [] as Array[String], "relógio para após fim de jogo")
	igual(Simulation.dormir(s), [] as Array[String], "não dorme após fim de jogo")


func test_burnout_avisa_antes_e_encerra_em_tres_dias() -> void:
	var s := Simulation.nova_partida({"origem": "autodidata", "semente": 13})
	s.estresse = 90
	s.humor = 10
	var e1 := Simulation.dormir(s)
	verdadeiro(e1.has("alerta_saude"), "alerta no dia 1 de burnout")
	verdadeiro(not Consequencias.encerrado(s), "não encerra no 1º dia")
	igual(int(s.saude["dias_burnout"]), 1)
	s.estresse = 90
	s.humor = 10
	Simulation.dormir(s)
	igual(int(s.saude["dias_burnout"]), 2)
	verdadeiro(not Consequencias.encerrado(s), "não encerra no 2º dia")
	s.estresse = 90
	s.humor = 10
	var e3 := Simulation.dormir(s)
	verdadeiro(e3.has("fim_de_jogo"), "encerra no 3º dia em burnout")
	igual(s.fim_de_jogo["tipo"], "burnout")


func test_avc_por_estresse_critico() -> void:
	var s := Simulation.nova_partida({"origem": "autodidata", "semente": 14})
	for i in 3:
		s.estresse = 99
		s.humor = 60
		var ev := Simulation.dormir(s)
		if i < 2:
			verdadeiro(not Consequencias.encerrado(s), "avisa antes do 3º dia de estresse crítico")
		else:
			verdadeiro(ev.has("fim_de_jogo"), "AVC no 3º dia de estresse >= 95")
			igual(s.fim_de_jogo["tipo"], "avc")


func test_pip_e_demissao_na_review_preservam_recebiveis() -> void:
	var s := Simulation.nova_partida({"origem": "autodidata", "semente": 15})
	ProcessoSeletivo.candidatar(s, Catalogo.vaga("technorte_jr"))
	var c := ProcessoSeletivo.situacao(s, "technorte_jr")
	c["etapa"] = "entrevista"
	ProcessoSeletivo.registrar_entrevista(s, c["id"], 100, 0)
	Contratacao.aceitar(s, c["id"])
	s.dia = int(s.emprego["inicio_dia"]) + 2
	while not Trabalho.dia_util(s):
		s.dia += 1
	Trabalho.preparar(s)
	s.trabalho["confianca"] = 15
	var ev_pip := Simulation.dormir(s)
	verdadeiro(ev_pip.has("aviso_demissao"), "confiança <= 20 envia aviso de PIP")
	verdadeiro(not s.emprego.is_empty(), "PIP dá chance de recuperação")
	# Fecha sprint em um dia útil sem bater meta e com confiança crítica -> demissão efetiva ao dormir.
	while not Trabalho.dia_util(s):
		s.dia += 1
	s.trabalho["confianca"] = 5
	var sprint: Dictionary = s.trabalho["sprint"]
	sprint["decorridos"] = int(sprint["dias"]) - 1
	sprint["entregas"] = 0
	var ev_dem := Simulation.dormir(s)
	verdadeiro(ev_dem.has("demitido"), "demissão disparada após review ruim com confiança crítica")
	verdadeiro(s.emprego.is_empty(), "vínculo encerrado")
	igual(c["etapa"], "demitido", "candidatura marcada como demitido")
	igual(ProcessoSeletivo.dias_para_refazer(s, "technorte_jr"), ProcessoSeletivo.DIAS_PARA_REFAZER)
	verdadeiro(not Banco.recebimentos(s).is_empty(), "salário dos dias trabalhados continua a receber")


func test_aposentadoria_exige_meta_sem_dividas_e_vence() -> void:
	var s := Simulation.nova_partida({"origem": "bootcamp", "semente": 16})
	s.saldo = Consequencias.meta_aposentadoria(s)
	verdadeiro(not Consequencias.pode_aposentar(s), "com dívida ainda não aposenta")
	s.dividas[0]["restantes"] = 0
	verdadeiro(Consequencias.pode_aposentar(s), "sem dívida nem boleto vencido pode aposentar")
	var ev := Consequencias.aposentar(s)
	verdadeiro(ev.has("fim_de_jogo"))
	igual(s.fim_de_jogo["tipo"], "aposentadoria")


func test_save_json_e_migracao_v11_sem_punicao_retroativa() -> void:
	var s := Simulation.nova_partida({"origem": "autodidata", "semente": 17})
	s.dia = 55
	s.estresse = 98
	s.humor = 10
	Banco.atualizar(s)
	var d := s.to_dict()
	d["schema_version"] = 11
	d.erase("saude")
	d.erase("fim_de_jogo")
	var migrado := GameState.from_dict(JSON.parse_string(JSON.stringify(d)))
	verdadeiro(not Consequencias.encerrado(migrado), "migração não encerra partida existente")
	igual(int(migrado.saude["inicio_dia"]), 56, "começa a cobrar no dia seguinte à migração")
	igual(Consequencias.maior_atraso_conta(migrado), 0, "carência protege boleto antigo na migração")
	# Após encerramento, JSON preserva todos os inteiros.
	migrado.saldo = Consequencias.meta_aposentadoria(migrado)
	Consequencias.aposentar(migrado)
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(migrado.to_dict())))
	igual(volta.fim_de_jogo["tipo"], "aposentadoria")
	verdadeiro(volta.fim_de_jogo["dia"] is int)
	verdadeiro(volta.fim_de_jogo["saldo"] is int)
	verdadeiro(volta.saude["dias_burnout"] is int)
