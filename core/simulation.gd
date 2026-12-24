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
	s.personagem = Aparencia.normalizar(s.personagem)
	s.pet = NecessidadesPet.normalizar(escolhas.get("pet", {}))

	s.regiao_grupo = escolhas.get("regiao_grupo", s.regiao_grupo)
	s.regiao_lugar = escolhas.get("regiao_lugar", s.regiao_lugar)
	s.moeda = Catalogo.REGIOES[s.regiao_grupo]["moeda"]
	s.aluguel = Catalogo.aluguel(s.regiao_grupo, s.regiao_lugar)
	s.saldo = Catalogo.saldo_inicial(s.aluguel)

	s.origem = escolhas.get("origem", s.origem)
	var origem: Dictionary = Catalogo.ORIGENS[s.origem]
	for stack in origem["stacks"]:
		s.stacks[stack] += origem["stacks"][stack]
	# Orçamento da origem dado uma vez, aqui; a distribuição acontece depois da chegada.
	s.progressao = Progressao.criar(s.origem)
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
	Banco.atualizar(s)
	Consequencias.preparar(s)
	return s


static func avancar_tempo(s: GameState, minutos: int, pet_dormindo := false) -> Array[String]:
	var eventos: Array[String] = []
	if Consequencias.encerrado(s) or minutos <= 0 or s.minuto >= GameClock.FIM_DIA:
		return eventos
	s.minuto = mini(s.minuto + minutos, GameClock.FIM_DIA)
	NecessidadesPet.avancar(s, float(minutos), pet_dormindo)
	eventos.append_array(Banco.atualizar(s))
	eventos.append_array(ProcessoSeletivo.atualizar(s))
	eventos.append_array(Trabalho.atualizar(s))
	if s.minuto >= GameClock.FIM_DIA:
		eventos.append("fim_do_dia")
	return eventos


static func dormir(s: GameState) -> Array[String]:
	var eventos: Array[String] = []
	if Consequencias.encerrado(s) or not Trabalho.pode_dormir(s):
		return eventos
	Trabalho.fechar_antes_de_dormir(s)
	var apagou := s.minuto >= GameClock.FIM_DIA
	var minutos_noite := NecessidadesPet.minutos_ate_acordar(s.minuto, Trabalho.hora_acordar(s))
	s.dia += 1
	s.minuto = Trabalho.hora_acordar(s)
	NecessidadesPet.avancar(s, float(minutos_noite))
	if not s.emprego.is_empty():
		s.emprego["pagamentos"] = Contratacao.proximos_pagamentos(s.emprego, s.dia)
	s.energia = ENERGIA_SE_APAGOU if apagou else ENERGIA_AO_ACORDAR
	if apagou:
		eventos.append("acordou_cansado")
	eventos.append_array(Banco.atualizar(s))
	eventos.append_array(Consequencias.ao_dormir(s, apagou))
	if Consequencias.encerrado(s):
		return eventos
	for conta in Banco.contas_abertas(s):
		if int(conta.get("vencimento", 0)) in [s.dia, s.dia - 1]:
			eventos.append("conta_vencendo")
			break
	eventos.append_array(ProcessoSeletivo.atualizar(s))
	eventos.append_array(GeradorVagas.novo_dia(s))
	if not ProcessoSeletivo.lembretes(s).is_empty():
		eventos.append("lembrete")
	eventos.append("dia_novo")
	return eventos


static func total_contas_do_mes(s: GameState) -> int:
	var total := s.aluguel
	for divida in s.dividas:
		if divida["restantes"] > 0:
			total += divida["parcela"]
	return total
