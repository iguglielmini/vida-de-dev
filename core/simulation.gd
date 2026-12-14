class_name Simulation
extends RefCounted
## Regras que mudam o estado do jogo. Funções puras: recebem o estado, alteram
## e devolvem a lista de eventos para a interface reagir. Nada aqui conhece cenas.

const ENERGIA_AO_ACORDAR := 100
const ENERGIA_SE_APAGOU := 80


## Cria a partida a partir das escolhas do Novo jogo:
## {personagem, pet, origem, regiao_grupo, regiao_lugar}
static func nova_partida(escolhas: Dictionary) -> GameState:
	var s := GameState.new()
	s.personagem.merge(escolhas.get("personagem", {}), true)
	s.nome = str(s.personagem.get("nome", "Dev")).strip_edges()
	if s.nome.is_empty():
		s.nome = "Dev"
	s.personagem["nome"] = s.nome
	s.pet = escolhas.get("pet", {}).duplicate()

	s.regiao_grupo = escolhas.get("regiao_grupo", s.regiao_grupo)
	s.regiao_lugar = escolhas.get("regiao_lugar", s.regiao_lugar)
	s.moeda = Catalogo.REGIOES[s.regiao_grupo]["moeda"]
	s.aluguel = Catalogo.aluguel(s.regiao_grupo, s.regiao_lugar)
	s.saldo = Catalogo.saldo_inicial(s.aluguel)

	s.origem = escolhas.get("origem", s.origem)
	var origem: Dictionary = Catalogo.ORIGENS[s.origem]
	for stack in origem["stacks"]:
		s.stacks[stack] += origem["stacks"][stack]
	var divida: Dictionary = origem["divida"]
	if not divida.is_empty():
		s.dividas.append({
			"nome": divida["nome"],
			"parcela": Catalogo.parcela_na_regiao(divida["parcela"], s.aluguel),
			"restantes": divida["vezes"],
		})
	if escolhas.has("semente"):
		s.semente = int(escolhas["semente"])
	else:
		s.semente = randi()
	GeradorVagas.preencher_inicio(s)
	return s


static func avancar_tempo(s: GameState, minutos: int) -> Array[String]:
	var eventos: Array[String] = []
	if minutos <= 0 or s.minuto >= GameClock.FIM_DIA:
		return eventos
	s.minuto = mini(s.minuto + minutos, GameClock.FIM_DIA)
	eventos.append_array(ProcessoSeletivo.atualizar(s))
	if s.minuto >= GameClock.FIM_DIA:
		eventos.append("fim_do_dia")
	return eventos


static func dormir(s: GameState) -> Array[String]:
	var eventos: Array[String] = []
	var apagou := s.minuto >= GameClock.FIM_DIA
	s.dia += 1
	s.minuto = GameClock.INICIO_DIA
	if not s.emprego.is_empty():
		s.emprego["pagamentos"] = Contratacao.proximos_pagamentos(s.emprego, s.dia)
	s.energia = ENERGIA_SE_APAGOU if apagou else ENERGIA_AO_ACORDAR
	if apagou:
		eventos.append("acordou_cansado")
	if s.dia >= s.proximo_aluguel:
		eventos.append_array(cobrar_contas_do_mes(s))
	eventos.append_array(ProcessoSeletivo.atualizar(s))
	eventos.append_array(GeradorVagas.novo_dia(s))
	if not ProcessoSeletivo.lembretes(s).is_empty():
		eventos.append("lembrete")
	eventos.append("dia_novo")
	return eventos


## A cada 30 dias: aluguel e uma parcela de cada dívida.
static func cobrar_contas_do_mes(s: GameState) -> Array[String]:
	var eventos: Array[String] = ["aluguel_cobrado"]
	s.saldo -= s.aluguel
	s.proximo_aluguel += GameState.DIAS_ENTRE_ALUGUEIS
	for divida in s.dividas:
		if divida["restantes"] <= 0:
			continue
		s.saldo -= divida["parcela"]
		divida["restantes"] -= 1
		eventos.append("parcela_cobrada")
	return eventos


static func total_contas_do_mes(s: GameState) -> int:
	var total := s.aluguel
	for divida in s.dividas:
		if divida["restantes"] > 0:
			total += divida["parcela"]
	return total
