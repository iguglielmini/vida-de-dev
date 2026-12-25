class_name GameState
extends RefCounted
## Estado completo de uma partida. Só guarda dados: as regras ficam em Simulation.
## Dinheiro sempre em centavos (int) da moeda da região.

const SCHEMA_VERSION := 16
const DIAS_ENTRE_ALUGUEIS := 30

var nome: String = "Dev"
var personagem: Dictionary = Catalogo.personagem_padrao()
var pet: Dictionary = {}                  # {tipo, raca, nome, necessidades}. Vazio = sem pet
var origem: String = "bootcamp"
var regiao_grupo: String = "brasil"
var regiao_lugar: String = "Paraíba"
var moeda: String = "R$"

var dia: int = 1                          # dia 1 é uma segunda-feira
var minuto: int = GameClock.INICIO_DIA    # minuto do dia (0 a 1439)

var saldo: int = 150000                   # R$ 1.500,00
var aluguel: int = 65000                  # R$ 650,00
var proximo_aluguel: int = DIAS_ENTRE_ALUGUEIS
var dividas: Array[Dictionary] = []       # {nome, parcela, restantes}
var extrato: Array[Dictionary] = []       # movimentações em centavos e saldo após cada uma
var contas: Array[Dictionary] = []        # boletos emitidos; pagos continuam no histórico
var folhas: Array[Dictionary] = []        # competências e parcelas de salário já creditadas

var energia: int = 100
var humor: int = 70
var estresse: int = 10
var stacks: Dictionary = {"front": 0, "back": 0, "mobile": 0, "devops": 0, "dados": 0}

var dias_de_trabalho: Array[int] = [1, 2, 3, 4, 5] # 1 = segunda ... 7 = domingo
var trabalho: Dictionary = {}              # jornada, onboarding, sprint e histórico
var veiculos: Array[String] = []          # bens comprados; sobrevivem à troca de emprego
var emprego: Dictionary = {}              # vínculo atual e calendário; vazio = sem emprego

var candidaturas: Array[Dictionary] = []  # ver ProcessoSeletivo
var mensagens: Array[Dictionary] = []     # caixa de entrada do celular
var contador_ids: int = 0
var vagas: Array[Dictionary] = []        # feed do Linkadão, ver GeradorVagas
var semente: int = 0                      # sorteios da partida (vagas do dia) saem daqui
var saude: Dictionary = {}                # autocuidado, alertas de saúde/inadimplência e contadores
var fim_de_jogo: Dictionary = {}          # vazio enquanto jogando; preenchido ao encerrar a carreira
var progressao: Dictionary = {}           # nível, XP e oito atributos de build (ver Progressao). Vazio = sem progressão
var estudos: Dictionary = {}              # DevLab (ADR 0019): histórico por desafio, tentativas aplicadas (ver Estudos)


func to_dict() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"nome": nome,
		"personagem": personagem.duplicate(),
		"pet": pet.duplicate(),
		"origem": origem,
		"regiao_grupo": regiao_grupo,
		"regiao_lugar": regiao_lugar,
		"moeda": moeda,
		"dia": dia,
		"minuto": minuto,
		"saldo": saldo,
		"aluguel": aluguel,
		"proximo_aluguel": proximo_aluguel,
		"dividas": dividas.duplicate(true),
		"extrato": extrato.duplicate(true),
		"contas": contas.duplicate(true),
		"folhas": folhas.duplicate(true),
		"energia": energia,
		"humor": humor,
		"estresse": estresse,
		"stacks": stacks.duplicate(),
		"dias_de_trabalho": dias_de_trabalho.duplicate(),
		"emprego": emprego.duplicate(true),
		"trabalho": trabalho.duplicate(true),
		"veiculos": veiculos.duplicate(),
		"candidaturas": candidaturas.duplicate(true),
		"mensagens": mensagens.duplicate(true),
		"contador_ids": contador_ids,
		"vagas": vagas.duplicate(true),
		"semente": semente,
		"saude": saude.duplicate(true),
		"fim_de_jogo": fim_de_jogo.duplicate(true),
		"progressao": progressao.duplicate(true),
		"estudos": estudos.duplicate(true),
	}


## Cria um estado a partir do save. O JSON devolve números como float, por isso os int().
static func from_dict(dados: Dictionary) -> GameState:
	var d := migrar(dados)
	var s := GameState.new()
	s.nome = str(d.get("nome", s.nome))
	s.personagem.merge(d.get("personagem", {}), true)
	s.personagem = Aparencia.normalizar(s.personagem)
	s.pet = NecessidadesPet.normalizar(d.get("pet", {}))
	s.origem = str(d.get("origem", s.origem))
	s.regiao_grupo = str(d.get("regiao_grupo", s.regiao_grupo))
	s.regiao_lugar = str(d.get("regiao_lugar", s.regiao_lugar))
	s.moeda = str(d.get("moeda", s.moeda))
	s.dia = int(d.get("dia", s.dia))
	s.minuto = int(d.get("minuto", s.minuto))
	s.saldo = int(d.get("saldo", s.saldo))
	s.aluguel = int(d.get("aluguel", s.aluguel))
	s.proximo_aluguel = int(d.get("proximo_aluguel", s.proximo_aluguel))
	for divida in d.get("dividas", []):
		s.dividas.append({
			"nome": str(divida["nome"]),
			"parcela": int(divida["parcela"]),
			"restantes": int(divida["restantes"]),
		})
	s.energia = int(d.get("energia", s.energia))
	s.humor = int(d.get("humor", s.humor))
	s.estresse = int(d.get("estresse", s.estresse))
	for stack in d.get("stacks", {}):
		s.stacks[stack] = int(d["stacks"][stack])
	var dias: Array = d.get("dias_de_trabalho", [1, 2, 3, 4, 5])
	s.dias_de_trabalho.assign(dias.map(func(x): return int(x)))
	s.candidaturas.assign(d.get("candidaturas", []))
	s.trabalho = _inteiros(d.get("trabalho", {}))
	s.veiculos.assign(d.get("veiculos", []))
	s.emprego = d.get("emprego", {}).duplicate(true)
	_normalizar_contrato(s.emprego)
	for c in s.candidaturas:
		_normalizar_contrato(c.get("condicoes", {}))
		_normalizar_contrato(c.get("proposta", {}))
	s.mensagens.assign(d.get("mensagens", []))
	s.contador_ids = int(d.get("contador_ids", 0))
	s.vagas.assign(d.get("vagas", []))
	s.semente = int(d.get("semente", 0))
	s.saude = _inteiros(d.get("saude", {}))
	s.fim_de_jogo = _inteiros(d.get("fim_de_jogo", {}))
	s.progressao = Progressao.normalizar(d.get("progressao", {}), s.origem)
	s.estudos = Estudos.normalizar(d.get("estudos", {}))
	s.extrato.assign(d.get("extrato", []))
	s.contas.assign(d.get("contas", []))
	s.folhas.assign(d.get("folhas", []))
	for lista in [s.extrato, s.contas, s.folhas]:
		for registro in lista:
			for campo in ["dia", "minuto", "valor", "saldo_apos", "vencimento", "divida", "paga_dia",
				"mes", "inicio", "fim", "dias_base", "salario", "bruto", "inss", "ir", "liquido", "dia_saldo",
				"dia_adiantamento", "adiantamento", "pago_adiantamento", "pago_saldo"]:
				if registro.has(campo):
					registro[campo] = int(registro[campo])
	if int(dados.get("schema_version", 1)) < 7:
		Banco.atualizar(s)
	return s


static func _normalizar_contrato(contrato: Dictionary) -> void:
	for campo in ["salario", "inicio_dia", "prazo", "aceita_dia", "banco_inicio", "folha_ate_mes", "trabalho_inicio_dia", "entrada_minuto", "saida_minuto", "daily_inicio_dia", "feriados_inicio_dia"]:
		if contrato.has(campo):
			contrato[campo] = int(contrato[campo])
	if contrato.has("dias_de_trabalho"):
		var dias: Array[int] = []
		for dia in contrato["dias_de_trabalho"]:
			dias.append(int(dia))
		contrato["dias_de_trabalho"] = dias
	for pagamento in contrato.get("pagamentos", []):
		pagamento["dia"] = int(pagamento.get("dia", 1))


## Atualiza saves antigos para o formato atual. Cada versão nova ganha um passo aqui.
@warning_ignore("integer_division")
static func migrar(dados: Dictionary) -> Dictionary:
	var d := dados.duplicate(true)
	var versao := int(d.get("schema_version", 1))
	if versao < 2:
		# v1 tinha só "regiao": "PB". A partir da v2 o personagem, o pet e a região completa entram no save.
		d.erase("regiao")
		d["regiao_grupo"] = "brasil"
		d["regiao_lugar"] = "Paraíba"
		d["pet"] = {"tipo": "cachorro", "raca": "caramelo", "nome": "Caramelo"}
		versao = 2
	if versao < 3:
		# v3: processo seletivo (candidaturas e mensagens do celular).
		d["candidaturas"] = []
		d["mensagens"] = []
		d["contador_ids"] = 0
		versao = 3
	if versao < 4:
		# v4: tempo de resposta por empresa, ghosting, convite e entrevista.
		for c in d.get("candidaturas", []):
			var enviada := int(c.get("enviada_em", 0))
			c["dia_envio"] = c.get("dia_envio", enviada / 1440)
			c["teste_em"] = c.get("teste_em", enviada + 180)
			c["sem_resposta"] = c.get("sem_resposta", false)
			c["remarcada"] = c.get("remarcada", false)
			if c.get("etapa", "") == "aprovada" and not c.has("convite_em"):
				c["convite_em"] = (int(c.get("dia_resultado", 0)) + 1) * 1440 + 8 * 60
		versao = 4
	if versao < 5:
		# v5: feed de vagas que muda todo dia. Saves antigos herdam as vagas fixas do catálogo.
		var dia := int(d.get("dia", 1))
		d["semente"] = hash(str(d.get("nome", "Dev")) + str(d.get("regiao_lugar", "")))
		d["vagas"] = []
		for v in Catalogo.VAGAS:
			var nova: Dictionary = v.duplicate(true)
			nova.merge({"tipo": "startup", "cor": "3f6fc4", "local": str(d.get("regiao_lugar", "")),
				"salario_oculto": false, "descricao": [v["requisito"]], "beneficio": "", "selos": [],
				"candidatos": 40, "postada_dia": dia, "expira_dia": dia + 7})
			d["vagas"].append(nova)
		versao = 5
	if versao < 6:
		# v6: condições congeladas, propostas acionáveis e emprego atual.
		Contratacao.migrar_save(d)
		versao = 6
	if versao < 7:
		# v7: banco manual. Preserva saldo e contas já debitadas pelo sistema antigo.
		d["extrato"] = [{"dia": int(d.get("dia", 1)), "minuto": int(d.get("minuto", GameClock.INICIO_DIA)),
			"descricao": "Saldo anterior", "categoria": "abertura", "valor": int(d.get("saldo", 150000)),
			"saldo_apos": int(d.get("saldo", 150000))}]
		d["contas"] = []
		d["folhas"] = []
		var emprego: Dictionary = d.get("emprego", {})
		if not emprego.is_empty():
			# A folha começa após a atualização, sem criar salários retroativos fictícios.
			emprego["banco_inicio"] = maxi(int(emprego.get("inicio_dia", 1)), int(d.get("dia", 1)) + 1)
			emprego.erase("folha_ate_mes")
		versao = 7
	if versao < 8:
		d["trabalho"] = {}
		d["veiculos"] = []
		var emprego: Dictionary = d.get("emprego", {})
		if not emprego.is_empty():
			emprego["trabalho_inicio_dia"] = maxi(int(emprego.get("inicio_dia", 1)), int(d.get("dia", 1)) + 1)
		versao = 8
	if versao < 9:
		# Preserva a jornada/tarefa em curso; a agenda nova não gera falta retroativa.
		var emprego: Dictionary = d.get("emprego", {})
		if not emprego.is_empty():
			emprego["daily_inicio_dia"] = int(d.get("dia", 1)) + 1
		var trabalho: Dictionary = d.get("trabalho", {})
		var jornada: Dictionary = trabalho.get("jornada", {})
		if not jornada.is_empty():
			jornada["agenda_daily"] = {"hora": 585, "limite": 615, "proxima": 585,
				"status": "concluida" if jornada.get("daily", false) else ("em_andamento" if jornada.get("fase", "") == "daily" else "dispensada"),
				"alerta": false, "chamadas": 0, "adiamentos": 0}
		versao = 9
	if versao < 10:
		# Desafios antigos continuam respondíveis; novos tickets recebem o novo formato.
		var trabalho: Dictionary = d.get("trabalho", {})
		if not trabalho.is_empty():
			trabalho["experiencia"] = trabalho.get("experiencia", {})
		var emprego: Dictionary = d.get("emprego", {})
		var area := DesafiosTrabalho.area_do_emprego(emprego, d.get("candidaturas", []))
		if not emprego.is_empty():
			emprego["stack"] = area
		var ativa := int(trabalho.get("jornada", {}).get("desafio", {}).get("tarefa", -1))
		for tarefa in trabalho.get("sprint", {}).get("tarefas", []):
			tarefa["bug"] = tarefa.get("bug", false)
			var variante := posmod(int(tarefa["id"]) + int(trabalho.get("sprint_numero", 1)) - 1, 3)
			tarefa["variante"] = variante
			if tarefa.get("etapa", "") != "concluida" and int(tarefa["id"]) != ativa:
				tarefa["titulo"] = DesafiosTrabalho.CATALOGO[area][variante][0]
		versao = 10
	if versao < 11:
		# Mantém o contador de dias, saldo, valores adquiridos e histórico. Só as
		# parcelas ainda futuras ganham a data civil equivalente do calendário antigo.
		var hoje := int(d.get("dia", 1))
		var pais := Feriados.pais_da_regiao(str(d.get("regiao_grupo", "brasil")), str(d.get("regiao_lugar", "")))
		var emprego: Dictionary = d.get("emprego", {})
		for c in d.get("candidaturas", []):
			for campo in ["condicoes", "proposta"]:
				if not c.get(campo, {}).is_empty():
					c[campo]["pais"] = pais
		if not emprego.is_empty():
			emprego["pais"] = pais
			emprego["feriados_inicio_dia"] = hoje + 1
			emprego["pagamentos"] = Contratacao.proximos_pagamentos(emprego, hoje)
		for f in d.get("folhas", []):
			f["dias_base"] = 30
			for campo in ["dia_adiantamento", "dia_saldo"]:
				if int(f.get(campo, 0)) > hoje:
					if campo == "dia_saldo" and f.get("pagamento", "") == "quinto_util":
						f[campo] = Banco._dia_pj(int(f["mes"]) + 1, "quinto_util", pais)
					else:
						f[campo] = Calendario.do_comercial(int(f[campo]))
		versao = 11
	if versao < 12:
		# v12: saúde, pets, inadimplência e fins de jogo, sem punição retroativa.
		var hoje := int(d.get("dia", 1))
		d["saude"] = {
			"dias_burnout": 0, "dias_avc": 0, "dia_acoes": hoje, "acoes_dia": [],
			"aviso_saude_dia": 0, "aviso_contas": [],
			"inicio_dia": hoje + 1, "carencia_contas_dia": hoje,
			"ultimo_relato": "", "entregas_totais": 0, "demissoes": 0,
		}
		d["fim_de_jogo"] = {}
		versao = 12
	if versao < 13:
		# v13: olhos, barba, expressão e acessórios. O desenho antigo continua válido.
		d["personagem"] = Aparencia.normalizar(d.get("personagem", {}))
		versao = 13
	if versao < 14:
		# v14: déficits do pet. Save antigo recebe os valores iniciais, sem punição.
		d["pet"] = NecessidadesPet.normalizar(d.get("pet", {}))
		versao = 14
	if versao < 15:
		# v15: progressão RPG (ADR 0015). Save antigo entra no nível da origem, atributos em 1,
		# sem pontos e com a distribuição inicial dada como feita: não ganha orçamento, dívida
		# nem revê a abertura. s.stacks, experiência e medidores ficam como estavam.
		d["progressao"] = Progressao.migrado(str(d.get("origem", "bootcamp")))
		versao = 15
	if versao < 16:
		# v16: estudos do DevLab (ADR 0019). Save antigo entra com histórico vazio,
		# sem XP retroativo nem tentativa aberta.
		d["estudos"] = {}
		versao = 16
	d["schema_version"] = versao
	return d


## Todos os números da jornada são contadores/centavos/minutos, nunca frações.
static func _inteiros(valor: Variant) -> Variant:
	if valor is Dictionary:
		var copia: Dictionary = {}
		for chave in valor:
			copia[chave] = _inteiros(valor[chave])
		return copia
	if valor is Array:
		var copia: Array = []
		for item in valor:
			copia.append(_inteiros(item))
		return copia
	return int(valor) if valor is float else valor
