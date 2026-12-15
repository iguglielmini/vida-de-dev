class_name Trabalho
extends RefCounted
## Máquina de estados do expediente. Tudo persiste: viagem, desafio, sprint e resumo.
const COLEGAS := [
	{"nome": "Nina", "fala": "Vamos reproduzir antes de culpar a rede.", "ajuda": 2, "aparencia": {"sexo": "f", "cabelo": "cacheado", "pele": "8a5a3a", "cor_roupa": "3f8fd6"}},
	{"nome": "Beto", "fala": "Na minha máquina funciona. Ela aceita visitas.", "ajuda": 1, "aparencia": {"barba": true, "corpo": "gordo", "cor_roupa": "3fa060"}},
	{"nome": "Lia", "fala": "Esse TODO já pode votar.", "ajuda": 3, "aparencia": {"sexo": "f", "altura": "alto", "cabelo": "longo", "cor_roupa": "8e5bd6"}},
	{"nome": "Caio", "fala": "Abri um ticket para descobrir onde abre ticket.", "ajuda": 1, "aparencia": {"oculos": true, "corpo": "magro", "pele": "c08552", "cor_roupa": "f2c14e"}},
]
const DESAFIOS := [
	{"titulo": "Login com amnésia", "pergunta": "O token expirou. Como o cliente deve reagir?", "opcoes": ["Renovar sessão ou pedir novo login", "Repetir para sempre", "Gravar a senha no log"], "explicacao": "Sessão expirada precisa de tratamento, não de fé."},
	{"titulo": "Carrinho generoso", "pergunta": "Dois cliques cobraram duas vezes. Como prevenir?", "opcoes": ["Usar uma chave de idempotência", "Esconder o botão depois de cobrar", "Pedir cliques mais conscientes"], "explicacao": "Repetir a requisição não deve duplicar a cobrança."},
	{"titulo": "Relatório infinito", "pergunta": "A consulta traz um milhão de linhas para a tela.", "opcoes": ["Paginar e filtrar no servidor", "Comprar um monitor maior", "Remover o timeout"], "explicacao": "O relatório precisa de páginas, não de férias."},
	{"titulo": "Deploy de sexta", "pergunta": "A nova versão derrubou o login. Primeiro passo?", "opcoes": ["Reverter e investigar com logs", "Apagar os logs", "Renomear o incidente como feature"], "explicacao": "Recuperar o serviço vem antes do tribunal do deploy."},
	{"titulo": "Soma corporativa", "pergunta": "0,1 + 0,2 não fecha a conta de dinheiro. O que usar?", "opcoes": ["Inteiros em centavos", "Mais casas na tela", "Arredondar o saldo do cliente para baixo"], "explicacao": "Dinheiro usa centavos inteiros, sem surpresa de ponto flutuante."},
	{"titulo": "Permissão criativa", "pergunta": "Um usuário alterou o ID na URL e viu dados alheios.", "opcoes": ["Validar autorização no servidor", "Ocultar o link", "Confiar no treinamento de ética"], "explicacao": "Conhecer o endereço não dá autorização."},
	{"titulo": "Teste com autoestima", "pergunta": "Qual teste detecta uma regressão de verdade?", "opcoes": ["Verificar o resultado de um caso real", "Verificar que true é true", "Remover o teste vermelho"], "explicacao": "O teste deve proteger o comportamento esperado."},
	{"titulo": "Cache eterno", "pergunta": "O preço mudou, mas o app exibe o antigo.", "opcoes": ["Invalidar ou expirar o cache", "Reiniciar todos os clientes por telefone", "Chamar o preço antigo de promoção"], "explicacao": "Cache precisa de uma estratégia de invalidação."},
]

static func horario(s: GameState) -> Dictionary:
	var escala := str(s.emprego.get("escala", ""))
	var inicio := 540
	if escala.contains("7h"):
		inicio = 420
	elif escala.contains("8h") and not escala.contains("18h"):
		inicio = 480
	return {"inicio": int(s.emprego.get("entrada_minuto", inicio)), "fim": int(s.emprego.get("saida_minuto", inicio + 540))}

static func dia_util(s: GameState) -> bool:
	return not s.emprego.is_empty() and s.dia >= maxi(int(s.emprego.get("inicio_dia", 1)), int(s.emprego.get("trabalho_inicio_dia", 1))) and GameClock.eh_dia_util(s.dia, s.dias_de_trabalho)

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
	var j: Dictionary = s.trabalho.get("jornada", {})
	if int(j.get("dia", 0)) != s.dia:
		s.trabalho["jornada"] = {"dia": s.dia, "fase": "pronto", "local": "casa", "daily": false,
			"pausas": 0, "almoco": false, "blocos": 0, "entregas": 0, "atraso": 0,
			"interrupcao": false, "fechada": false, "colega": posmod(s.semente + s.dia, COLEGAS.size())}

static func _nova_sprint(s: GameState) -> void:
	var t := s.trabalho
	t["sprint_numero"] = int(t.get("sprint_numero", 0)) + 1
	var dias := 7 + posmod(s.semente + int(t["sprint_numero"]), 9)
	var tarefas: Array[Dictionary] = []
	for i in dias * 2:
		var desafio_id := posmod(i + int(t["sprint_numero"]) - 1, DESAFIOS.size())
		tarefas.append({"id": i, "desafio": desafio_id, "titulo": DESAFIOS[desafio_id]["titulo"], "etapa": "a_fazer", "tentativas": 0})
	t["sprint"] = {"dias": dias, "decorridos": 0, "tarefas": tarefas, "entregas": 0}

static func colega(s: GameState) -> Dictionary:
	return COLEGAS[int(s.trabalho.get("jornada", {}).get("colega", 0)) % COLEGAS.size()]

static func _nota(s: GameState, texto: String) -> void:
	s.trabalho["aviso"] = texto

static func _confianca(s: GameState, delta: int) -> void:
	s.trabalho["confianca"] = clampi(int(s.trabalho.get("confianca", 60)) + delta, 0, 100)

static func _gastar(s: GameState, minutos: int, energia: int = 0, estresse: int = 0) -> Array[String]:
	s.energia = clampi(s.energia - energia, 0, 100)
	s.estresse = clampi(s.estresse + estresse, 0, 100)
	return Simulation.avancar_tempo(s, minutos)

static func _entrar(s: GameState, chegada: int = -1) -> void:
	var j: Dictionary = s.trabalho["jornada"]
	j["local"] = "casa" if remoto(s) else "escritorio"
	j["atraso"] = maxi(0, (s.minuto if chegada < 0 else chegada) - int(horario(s)["inicio"]))
	j["iniciou"] = true
	if int(j["atraso"]) > 0:
		_confianca(s, -mini(12, ceili(int(j["atraso"]) / 15.0)))
		_nota(s, "Chegou %d min atrasado. O chefe já mandou um 'bom dia?'" % int(j["atraso"]))
	j["fase"] = "daily" if s.trabalho.get("onboarding", false) else "onboarding"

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
	if dia_util(s) and s.minuto >= int(horario(s)["fim"]) and not j.get("fechada", false) and j.get("fase", "") != "trajeto":
		_fechar_dia(s)
		eventos.append("trabalho_atualizado")
	var sair := int(horario(s)["inicio"]) - (0 if remoto(s) else 120)
	if dia_util(s) and s.minuto >= sair and s.minuto < int(horario(s)["fim"]) and not j.get("lembrete", false):
		j["lembrete"] = true
		eventos.append("hora_trabalho")
	return eventos

static func _fechar_dia(s: GameState) -> void:
	var t := s.trabalho
	var j: Dictionary = t["jornada"]
	if j.get("fechada", false):
		return
	j["fechada"] = true
	if not j.get("iniciou", false):
		_confianca(s, -15)
	elif s.minuto < int(horario(s)["fim"]):
		_confianca(s, -5)
	var sprint: Dictionary = t["sprint"]
	sprint["decorridos"] = int(sprint["decorridos"]) + 1
	t["resumo"] = "%s · %d entrega(s), %d min de atraso. Confiança: %d/100." % [
		"Expediente encerrado" if j.get("iniciou", false) else "Falta registrada", int(j["entregas"]), int(j["atraso"]), int(t["confianca"])]
	if int(sprint["decorridos"]) >= int(sprint["dias"]):
		var entregas := int(sprint["entregas"])
		var meta := int(sprint["dias"]) * 2
		_confianca(s, 8 if entregas >= meta else -8)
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
	var tarefa: Dictionary = s.trabalho["sprint"]["tarefas"][id]
	var base: Dictionary = DESAFIOS[int(tarefa.get("desafio", posmod(id + int(s.trabalho["sprint_numero"]) - 1, DESAFIOS.size())))]
	var deslocamento := posmod(s.semente + s.dia + id, 3)
	var opcoes: Array[String] = []
	for i in 3:
		opcoes.append(base["opcoes"][(i + deslocamento) % 3])
	return {"tarefa": id, "pergunta": base["pergunta"], "opcoes": opcoes,
		"correta": posmod(-deslocamento, 3), "explicacao": base["explicacao"]}

static func agir(s: GameState, acao: String, valor: int = 0) -> Array[String]:
	if s.emprego.is_empty():
		return []
	preparar(s)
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
	if acao == "home" and fase == "pronto" and not remoto(s) and int(t.get("pedido_dia", 0)) != s.dia and s.minuto < int(horario(s)["inicio"]):
		t["pedido_dia"] = s.dia
		var autorizado := posmod(s.semente + s.dia, 5) < 3
		if autorizado:
			t["home_dia"] = s.dia
		_nota(s, "Home office autorizado hoje. A VPN acredita na sua história." if autorizado else "Pedido negado. O chefe precisa ver sua cadeira ocupada.")
		return ["trabalho_atualizado"]
	if acao == "iniciar" and fase == "pronto" and remoto(s) and s.minuto >= int(horario(s)["inicio"]) and s.minuto < int(horario(s)["fim"]):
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
		j["fase"] = "daily"
		_confianca(s, 3 if valor == 0 else -3)
		_nota(s, "Acesso liberado. O manual ajuda a revisar: teste antes do deploy." if valor == 0 else "Pulou o manual. Agora todo erro é uma descoberta.")
		eventos.append_array(_gastar(s, 30 if valor != 2 else 5, 3))
	elif acao == "daily" and fase == "daily" and valor in [0, 1, 2]:
		j["daily"] = true
		j["fase"] = "quadro"
		_confianca(s, -3 if valor == 2 else 2)
		j["ajuda"] = valor == 1
		_nota(s, str(colega(s)["fala"]) if valor == 1 else "Daily concluída. Os cinco minutinhos custaram quinze.")
		eventos.append_array(_gastar(s, 15, 2, 2 if valor == 2 else 0))
	elif acao == "tarefa" and fase == "quadro":
		var tarefas: Array = t["sprint"]["tarefas"]
		if valor < 0 or valor >= tarefas.size() or tarefas[valor]["etapa"] == "concluida" or s.energia < 10 or s.minuto > int(horario(s)["fim"]) - 90:
			return []
		var tarefa: Dictionary = tarefas[valor]
		j["desafio"] = desafio(s, valor)
		if tarefa["etapa"] == "revisao":
			j["desafio"] = {"tarefa": valor, "pergunta": "O PR está pronto. Qual evidência permite aprovar?",
				"opcoes": ["Teste do caso corrigido e dos casos afetados", "Só o selo verde da pipeline", "O autor disse que confia"], "correta": 0,
				"explicacao": "Revisão verifica comportamento e evita regressões."}
		else:
			tarefa["etapa"] = "andamento"
		j["fase"] = "desafio"
	elif acao == "responder" and fase == "desafio" and valor in [0, 1, 2]:
		if s.minuto > int(horario(s)["fim"]) - 90:
			j.erase("desafio")
			j["fase"] = "quadro"
			_nota(s, "O horário acabou para este bloco. A tarefa continua na próxima jornada.")
			return ["trabalho_atualizado"]
		var d: Dictionary = j["desafio"]
		var tarefa: Dictionary = t["sprint"]["tarefas"][int(d["tarefa"])]
		var acertou := valor == int(d["correta"])
		tarefa["tentativas"] = int(tarefa["tentativas"]) + 1
		if acertou:
			if tarefa["etapa"] == "revisao":
				tarefa["etapa"] = "concluida"
				j["entregas"] = int(j["entregas"]) + 1
				t["sprint"]["entregas"] = int(t["sprint"]["entregas"]) + 1
			else:
				tarefa["etapa"] = "revisao"
			_confianca(s, 1)
		else:
			_confianca(s, -2)
		j["blocos"] = int(j["blocos"]) + 1
		j.erase("desafio")
		j["fase"] = "interrupcao" if int(j["blocos"]) == 2 and not j["interrupcao"] else "quadro"
		_nota(s, ("Boa! " if acertou else "Retrabalho. ") + str(d["explicacao"]))
		var custo := 14 - (4 if t.get("manual", false) else 0) - (int(colega(s)["ajuda"]) if j.get("ajuda", false) else 0)
		eventos.append_array(_gastar(s, mini(90, int(horario(s)["fim"]) - s.minuto), custo, 1 if acertou else 6))
	elif acao == "interrupcao" and fase == "interrupcao" and valor in [0, 1, 2]:
		j["interrupcao"] = true
		j["fase"] = "quadro"
		_nota(s, ["Você ajudou o colega. A reunião ganhou ata e perdeu o mistério.", "Alinhou para depois. O foco sobreviveu.", "Ignorou o chamado. O colega mandou um 'oi sumido'."][valor])
		_confianca(s, [2, 1, -3][valor])
		eventos.append_array(_gastar(s, [30, 5, 0][valor], 2, [0, 1, 4][valor]))
	elif acao == "pausa" and fase == "quadro" and int(j["pausas"]) < 2:
		j["pausas"] = int(j["pausas"]) + 1
		eventos.append_array(_gastar(s, 15, -15, -5))
		_nota(s, "Pausa feita. O café não resolve o legado, mas ajuda.")
	elif acao == "almoco" and fase == "quadro" and not j["almoco"]:
		j["almoco"] = true
		eventos.append_array(_gastar(s, 60, -25, -8))
		_nota(s, "Almoço concluído. Uma hora sem mastigar requisito.")
	elif acao == "cumprir" and fase == "quadro":
		eventos.append_array(_gastar(s, int(horario(s)["fim"]) - s.minuto, 5, 2))
	else:
		return []
	eventos.append("trabalho_atualizado")
	return eventos
