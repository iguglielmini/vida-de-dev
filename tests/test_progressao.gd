extends "res://tests/caso_de_teste.gd"
## Progressão RPG (ADR 0015, lote Evolução V1): motor de domínio, sem interface.
## Fixtures novas; nenhum teste credita XP por fonte real do jogo (ainda não existem).


func _partida(origem: String) -> GameState:
	return Simulation.nova_partida({"origem": origem, "semente": 7})


## Distribui todos os pontos livres da origem pelo caminho real (IDs em sequência).
func _distribuir(s: GameState, ordem: Array) -> void:
	var i := 0
	while Progressao.saldo(s, Progressao.POOL_LIVRES) > 0:
		Progressao.atribuir(s, ordem[i % ordem.size()], Progressao.POOL_LIVRES, Progressao.proxima_operacao(s))
		i += 1


func test_curva_de_xp_e_limiares() -> void:
	igual(Progressao.xp_limiar(1), 0, "nível 1 começa em 0")
	igual(Progressao.xp_limiar(2), 100, "nível 2 em 100")
	igual(Progressao.xp_limiar(5), 1000, "nível 5 em 1.000")
	igual(Progressao.xp_limiar(100), 495000, "nível 100 em 495.000")
	igual(Progressao.xp_maximo(), 495000)
	igual(Progressao.nivel_por_xp(0), 1)
	igual(Progressao.nivel_por_xp(99), 1)
	igual(Progressao.nivel_por_xp(100), 2)
	igual(Progressao.nivel_por_xp(1499), 5)
	igual(Progressao.nivel_por_xp(1500), 6)
	igual(Progressao.nivel_por_xp(495000), 100)
	igual(Progressao.nivel_por_xp(999999), 100, "não passa de 100")
	for nivel in range(1, 100):
		igual(Progressao.xp_limiar(nivel + 1) - Progressao.xp_limiar(nivel), nivel * 100, "faixa do nível %d" % nivel)


func test_tres_origens_comecam_com_nivel_pontos_e_base_1() -> void:
	var esperado := {"faculdade": [5, 10], "bootcamp": [2, 4], "autodidata": [1, 4]}
	for origem in esperado:
		var s := _partida(origem)
		igual(Progressao.level(s), esperado[origem][0], origem + " nível")
		igual(Progressao.saldo(s, Progressao.POOL_LIVRES), esperado[origem][1], origem + " livres")
		igual(Progressao.saldo(s, Progressao.POOL_TECNICOS), 0, origem + " técnicos")
		igual(Progressao.xp_da_faixa(s), 0, origem + " começa no zero da faixa")
		igual(Progressao.xp_da_proxima(s), esperado[origem][0] * 100, origem + " faixa")
		verdadeiro(Progressao.gate_pendente(s), origem + " pede distribuição inicial")
		for id in Progressao.TODOS:
			igual(Progressao.valor(s, id), 1, origem + " " + id + " base 1")
	var f := _partida("faculdade")
	igual(Progressao.xp_da_faixa(f), 0, "Faculdade L5 em 0/500")
	igual(Progressao.xp_da_proxima(f), 500)


func test_origem_nao_muda_divida_nem_stacks_legadas() -> void:
	for origem in Catalogo.ORIGENS:
		var s := _partida(origem)
		var antiga := GameState.new()
		antiga.origem = origem
		for stack in Catalogo.ORIGENS[origem]["stacks"]:
			antiga.stacks[stack] += Catalogo.ORIGENS[origem]["stacks"][stack]
		igual(s.stacks, antiga.stacks, origem + ": stacks 0–5 iguais às de antes")
		igual(s.dividas.size(), 0 if Catalogo.ORIGENS[origem]["divida"].is_empty() else 1, origem + ": uma dívida no máximo")
		verdadeiro(not s.stacks.has("ia") and not s.stacks.has("qa"), "IA e QA não entram nas stacks legadas")


func test_inicial_so_livres_e_comecar_exige_saldo_zero() -> void:
	var s := _partida("bootcamp")
	igual(Progressao.motivo_bloqueio(s, "front", Progressao.POOL_TECNICOS), "inicial_so_livres")
	verdadeiro(not Progressao.comecar_carreira(s), "não começa com pontos sobrando")
	verdadeiro(Progressao.atribuir(s, "carisma", Progressao.POOL_LIVRES, "op-1"), "livre vale para pessoal")
	igual(Progressao.valor(s, "carisma"), 2)
	igual(Progressao.saldo(s, Progressao.POOL_LIVRES), 3)
	_distribuir(s, ["back"])
	igual(Progressao.valor(s, "back"), 4)
	verdadeiro(Progressao.pode_comecar(s))
	verdadeiro(Progressao.comecar_carreira(s), "começa com tudo distribuído")
	verdadeiro(not Progressao.gate_pendente(s))
	verdadeiro(not Progressao.comecar_carreira(s), "só uma vez")


func test_id_de_operacao_bloqueia_duplo_toque_e_replay() -> void:
	var s := _partida("faculdade")
	var op := Progressao.proxima_operacao(s)
	igual(op, "op-1")
	verdadeiro(Progressao.atribuir(s, "ia", Progressao.POOL_LIVRES, op))
	verdadeiro(not Progressao.atribuir(s, "ia", Progressao.POOL_LIVRES, op), "mesmo ID não debita de novo")
	verdadeiro(not Progressao.atribuir(s, "qa", Progressao.POOL_LIVRES, "op-9"), "ID fora da sequência recusado")
	verdadeiro(not Progressao.atribuir(s, "qa", Progressao.POOL_LIVRES, ""), "sem ID recusado")
	igual(Progressao.valor(s, "ia"), 2)
	igual(Progressao.valor(s, "qa"), 1)
	igual(Progressao.saldo(s, Progressao.POOL_LIVRES), 9)
	igual(Progressao.proxima_operacao(s), "op-2", "sequência anda só com operação efetivada")


func test_invalidos_nao_debitam() -> void:
	var s := _partida("autodidata")
	var antes := s.progressao.duplicate(true)
	for caso in [["xyz", Progressao.POOL_LIVRES], ["front", "bonus"], ["front", ""]]:
		verdadeiro(not Progressao.atribuir(s, caso[0], caso[1], Progressao.proxima_operacao(s)), "recusa %s/%s" % caso)
	igual(s.progressao, antes, "nada mudou")
	_distribuir(s, ["devops"])
	Progressao.comecar_carreira(s)
	igual(Progressao.motivo_bloqueio(s, "devops", Progressao.POOL_LIVRES), "sem_saldo")
	verdadeiro(not Progressao.atribuir(s, "devops", Progressao.POOL_LIVRES, Progressao.proxima_operacao(s)))
	igual(Progressao.saldo(s, Progressao.POOL_LIVRES), 0, "saldo nunca negativo")


func test_xp_varios_niveis_pontos_e_pools() -> void:
	var s := _partida("bootcamp")
	verdadeiro(not Progressao.conceder_xp(s, 100, "antes-do-gate")["ok"], "sem XP antes da distribuição inicial")
	_distribuir(s, ["front"])
	Progressao.comecar_carreira(s)
	# Nível 2 (100 XP). Para o 5 são 1.000: +900 sobe 3 níveis de uma vez e sobra 0.
	var r := Progressao.conceder_xp(s, 900, "fixture-1")
	verdadeiro(r["ok"])
	igual([r["de"], r["para"], r["niveis"]], [2, 5, 3])
	igual(Progressao.saldo(s, Progressao.POOL_TECNICOS), 3)
	igual(Progressao.saldo(s, Progressao.POOL_LIVRES), 3)
	# Excedente fica na faixa.
	Progressao.conceder_xp(s, 650, "fixture-2")
	igual(Progressao.level(s), 6)
	igual(Progressao.xp_da_faixa(s), 150, "1.650 − 1.500 = 150 na faixa do 6")
	igual(Progressao.xp_da_proxima(s), 600)
	verdadeiro(not Progressao.conceder_xp(s, 650, "fixture-2")["ok"], "evento repetido não paga")
	igual(Progressao.conceder_xp(s, 0, "fixture-3")["motivo"], "quantidade_invalida")
	igual(Progressao.conceder_xp(s, 10, " ")["motivo"], "evento_sem_id")
	# Técnico só nas hard skills; livre em qualquer.
	igual(Progressao.motivo_bloqueio(s, "humor", Progressao.POOL_TECNICOS), "tecnico_so_hard")
	verdadeiro(Progressao.atribuir(s, "qa", Progressao.POOL_TECNICOS, Progressao.proxima_operacao(s)))
	verdadeiro(Progressao.atribuir(s, "energia", Progressao.POOL_LIVRES, Progressao.proxima_operacao(s)))
	igual(Progressao.valor(s, "energia"), 2)
	igual(s.energia, 100, "medidor de energia intacto")
	igual(s.humor, 70, "medidor de humor intacto")


func test_99_para_100_e_cap() -> void:
	var s := _partida("autodidata")
	_distribuir(s, ["back"])
	Progressao.comecar_carreira(s)
	Progressao.conceder_xp(s, Progressao.xp_limiar(99) - Progressao.xp_limiar(1), "ate-99")
	igual(Progressao.level(s), 99)
	var tec := Progressao.saldo(s, Progressao.POOL_TECNICOS)
	var r := Progressao.conceder_xp(s, 50000, "99-100")
	igual([r["para"], r["niveis"]], [100, 1], "última transição")
	igual(Progressao.saldo(s, Progressao.POOL_TECNICOS), tec + 1, "+1 técnico")
	igual(int(s.progressao["xp"]), 495000, "XP para no máximo")
	verdadeiro(Progressao.no_nivel_maximo(s))
	igual(Progressao.xp_da_faixa(s), 0)
	igual(Progressao.xp_da_proxima(s), 0)
	igual(Progressao.conceder_xp(s, 10, "depois-do-100")["motivo"], "nivel_maximo", "sem nível novo")


func test_atributo_100_nao_debita() -> void:
	var s := _partida("autodidata")
	_distribuir(s, ["front"])
	Progressao.comecar_carreira(s)
	s.progressao["atributos"]["front"] = 100
	s.progressao["livres"] = 2
	igual(Progressao.motivo_bloqueio(s, "front", Progressao.POOL_LIVRES), "no_maximo")
	verdadeiro(not Progressao.atribuir(s, "front", Progressao.POOL_LIVRES, Progressao.proxima_operacao(s)))
	igual(Progressao.saldo(s, Progressao.POOL_LIVRES), 2, "valor no máximo não debita")
	verdadeiro(Progressao.atribuir(s, "back", Progressao.POOL_LIVRES, Progressao.proxima_operacao(s)), "pontos restantes continuam utilizáveis")


func test_orcamento_ao_nivel_maximo_obriga_especializar() -> void:
	igual(Progressao.orcamento_total("faculdade"), 200)
	igual(Progressao.orcamento_total("bootcamp"), 200)
	igual(Progressao.orcamento_total("autodidata"), 202)
	var possivel := Progressao.TODOS.size() * (Progressao.MAX_ATRIBUTO - Progressao.MIN_ATRIBUTO)
	igual(possivel, 792)
	for origem in Progressao.ORIGENS:
		verdadeiro(Progressao.orcamento_total(origem) < possivel, origem + " não maximiza tudo")
	# Simulação: nível 1 → 100 de uma origem soma exatamente o orçamento.
	var s := _partida("autodidata")
	_distribuir(s, ["ia"])
	Progressao.comecar_carreira(s)
	for i in range(1, 100):
		Progressao.conceder_xp(s, i * 100, "sim-%d" % i)
	igual(Progressao.level(s), 100)
	igual(Progressao.saldo(s, Progressao.POOL_TECNICOS) + Progressao.saldo(s, Progressao.POOL_LIVRES), 198, "99 transições × 2")


func test_save_vai_e_volta_e_retoma_parcial() -> void:
	var s := _partida("faculdade")
	for i in 3:
		Progressao.atribuir(s, "back", Progressao.POOL_LIVRES, Progressao.proxima_operacao(s))
	var lido := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(lido.progressao, s.progressao, "progressão inteira volta do JSON")
	verdadeiro(Progressao.gate_pendente(lido), "parcial volta ao gate")
	igual(Progressao.valor(lido, "back"), 4, "sem resetar alocações")
	igual(Progressao.saldo(lido, Progressao.POOL_LIVRES), 7)
	igual(Progressao.proxima_operacao(lido), "op-4", "ID continua estável depois de carregar")
	verdadeiro(not Progressao.atribuir(lido, "back", Progressao.POOL_LIVRES, "op-3"), "replay de operação já salva")
	igual(lido.dividas, s.dividas, "carregar não cria dívida")


func test_save_v14_migra_sem_orcamento_divida_nem_gate() -> void:
	for origem in Progressao.ORIGENS:
		var s := _partida(origem)
		s.stacks["back"] = 5
		s.trabalho["experiencia"] = {"back": 7}
		var d := s.to_dict()
		d.erase("progressao")
		d["schema_version"] = 14
		var lido := GameState.from_dict(d)
		igual(lido.progressao["level"], Progressao.ORIGENS[origem][0], origem + ": nível da origem")
		igual(Progressao.saldo(lido, Progressao.POOL_LIVRES), 0, origem + ": sem orçamento")
		igual(Progressao.saldo(lido, Progressao.POOL_TECNICOS), 0)
		verdadeiro(not Progressao.gate_pendente(lido), origem + ": sem distribuição inicial")
		verdadeiro(bool(lido.progressao["legado"]))
		for id in Progressao.TODOS:
			igual(Progressao.valor(lido, id), 1)
		igual(lido.stacks["back"], 5, "stack legada intacta")
		igual(lido.trabalho["experiencia"]["back"], 7, "experiência intacta")
		igual(lido.dividas, s.dividas, "mesma dívida")
		igual(lido.saldo, s.saldo, "mesmo saldo")
		igual(lido.to_dict()["schema_version"], GameState.SCHEMA_VERSION, "migra até o schema atual")


func test_normalizar_limita_valores_corrompidos() -> void:
	var p := Progressao.normalizar({"xp": 9999999, "tecnicos": -4, "livres": 2.0,
		"atributos": {"front": 500, "qa": -1, "back": 7.0}, "inicial_concluida": true, "operacoes": 3.0}, "bootcamp")
	igual(p["level"], 100)
	igual(p["xp"], 495000)
	igual(p["tecnicos"], 0)
	igual(p["livres"], 2)
	igual(p["atributos"]["front"], 100)
	igual(p["atributos"]["qa"], 1)
	igual(p["atributos"]["back"], 7)
	igual(typeof(p["atributos"]["back"]), TYPE_INT)
	igual(p["operacoes"], 3)
