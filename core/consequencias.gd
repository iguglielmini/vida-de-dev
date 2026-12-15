class_name Consequencias
extends RefCounted
## Regras de saúde, humor, pets, inadimplência, PIP/demissão e fins de jogo.
## Funções puras: recebem GameState e devolvem eventos (Array[String]).

const ESTRESSE_ALERTA := 80
const ESTRESSE_AVC := 95
const ESTRESSE_BURNOUT := 85
const HUMOR_BURNOUT := 20
const HUMOR_COLAPSO := 5
const DIAS_LIMITE_SAUDE := 3

const CONFIANCA_PIP := 20
const CONFIANCA_RECUPERAR_PIP := 35
const CONFIANCA_DEMISSAO := 10

const DIAS_AVISO_CONTA := 7
const DIAS_FALENCIA_CONTA := 15
const ALUGUEIS_APOSENTADORIA := 120

## Efeito diário passivo de cada raça (ao acordar) e relato ao cuidar no app Saúde.
const EFEITOS_PET := {
	"peixe": {"humor": 1, "estresse": -1, "energia": 0, "acao": "Observar o aquário",
		"relato": "Você passou 20 min olhando o aquário. Nenhum bug foi resolvido, mas a pressão baixou."},
	"laranja": {"humor": 3, "estresse": -1, "energia": 0, "acao": "Fazer carinho no gato",
		"relato": "Ele ronronou e quase deu force push na main. Valeu cada segundo."},
	"frajola": {"humor": 3, "estresse": -2, "energia": 0, "acao": "Brincar com o gato",
		"relato": "Ele derrubou uma caneca e te encarou sem culpa. Humor restaurado."},
	"siames": {"humor": 3, "estresse": -1, "energia": 0, "acao": "Conversar com o gato",
		"relato": "Ele miou por 20 minutos com mais convicção que o PO na planning."},
	"persa": {"humor": 5, "estresse": -2, "energia": -5, "acao": "Escovar o persa",
		"relato": "Escovação completa. Cansou o braço, mas a majestade aprovou."},
	"caramelo": {"humor": 4, "estresse": -2, "energia": 0, "acao": "Passear com o cachorro",
		"relato": "Passeio na rua. O caramelo cumprimentou o bairro inteiro e te lembrou que existe sol."},
	"pug": {"humor": 3, "estresse": -2, "energia": 0, "acao": "Voltinha curta com o pug",
		"relato": "Dois quarteirões e três pausas pra respirar. O ritmo certo da vida."},
	"golden": {"humor": 4, "estresse": -2, "energia": 0, "acao": "Passear no parque",
		"relato": "Seu golden fez amizade com um tech lead aleatório. Networking de quatro patas."},
	"salsicha": {"humor": 3, "estresse": -1, "energia": 0, "acao": "Passear com o salsicha",
		"relato": "Ele latiu até pro vento. Pelo menos não foi na sua daily."},
}

## Ações de autocuidado disponíveis no app Saúde (1x por dia cada).
## custo_base em centavos para a Paraíba (aluguel base R$ 650), escalado pela região.
const CUIDADOS := {
	"caminhada": {"nome": "Caminhada no quarteirão", "minutos": 30, "custo_base": 0, "energia": -8, "humor": 6, "estresse": -10,
		"relato": "Você viu árvores que não são binárias. A cabeça deu uma esfriada."},
	"lanche": {"nome": "Café e lanche caprichado", "minutos": 20, "custo_base": 3500, "energia": 15, "humor": 8, "estresse": -6,
		"relato": "Carboidrato e café fresco resolveram metade dos seus bugs emocionais."},
	"terapia": {"nome": "Sessão de terapia online", "minutos": 60, "custo_base": 15000, "energia": -5, "humor": 14, "estresse": -25,
		"relato": "O terapeuta perguntou se o prazo é real ou só ansiedade do gerente."},
	"pet": {"nome": "Cuidar do pet", "minutos": 20, "custo_base": 0, "energia": -5, "humor": 10, "estresse": -8,
		"relato": "Tempo de qualidade longe da tela."},
}
const ORDEM_CUIDADOS := ["caminhada", "lanche", "terapia", "pet"]


static func preparar(s: GameState) -> void:
	if s.saude.is_empty():
		s.saude = {
			"dias_burnout": 0,
			"dias_avc": 0,
			"dia_acoes": s.dia,
			"acoes_dia": [],
			"aviso_saude_dia": 0,
			"aviso_contas": [],
			"inicio_dia": 1,
			"carencia_contas_dia": 0,
			"ultimo_relato": "",
			"entregas_totais": 0,
			"demissoes": 0,
		}
	if not s.saude.has("acoes_dia"):
		s.saude["acoes_dia"] = []
	if not s.saude.has("aviso_contas"):
		s.saude["aviso_contas"] = []
	if int(s.saude.get("dia_acoes", 0)) != s.dia:
		s.saude["dia_acoes"] = s.dia
		s.saude["acoes_dia"] = []


static func encerrado(s: GameState) -> bool:
	return not s.fim_de_jogo.is_empty()


static func efeito_pet(s: GameState) -> Dictionary:
	if s.pet.is_empty():
		return {}
	return EFEITOS_PET.get(str(s.pet.get("raca", "")), {})


static func resumo_pet(s: GameState) -> String:
	if s.pet.is_empty():
		return "Sem pet · humor cai mais rápido sob estresse."
	var e := efeito_pet(s)
	var nome := Catalogo.descrever_pet(s.pet)
	if e.is_empty():
		return nome
	var partes: Array[String] = ["+%d humor/dia" % int(e["humor"])]
	if int(e["estresse"]) < 0:
		partes.append("%d estresse/dia" % int(e["estresse"]))
	if int(e["energia"]) < 0:
		partes.append("%d energia/dia" % int(e["energia"]))
	return "%s · %s" % [nome, ", ".join(partes)]


static func custo_cuidado(s: GameState, acao: String) -> int:
	var dados: Dictionary = CUIDADOS.get(acao, {})
	var base := int(dados.get("custo_base", 0))
	if base <= 0:
		return 0
	return Catalogo.parcela_na_regiao(base, s.aluguel)


static func nome_cuidado(s: GameState, acao: String) -> String:
	if acao == "pet":
		var e := efeito_pet(s)
		if not e.is_empty():
			return str(e["acao"])
	return str(CUIDADOS.get(acao, {}).get("nome", acao))


static func pode_cuidar(s: GameState, acao: String) -> bool:
	return motivo_bloqueio(s, acao).is_empty()


static func motivo_bloqueio(s: GameState, acao: String) -> String:
	preparar(s)
	if encerrado(s):
		return "Partida encerrada."
	if not CUIDADOS.has(acao):
		return "Ação inválida."
	if acao == "pet" and s.pet.is_empty():
		return "Você ainda não tem um pet."
	if not Trabalho.pode_dormir(s):
		return "Disponível apenas quando estiver em casa."
	if s.minuto >= GameClock.FIM_DIA:
		return "Já passou das 23h. Hora de dormir."
	var feitas: Array = s.saude.get("acoes_dia", [])
	if feitas.has(acao):
		return "Já feito hoje."
	var dados: Dictionary = CUIDADOS[acao]
	var custo := custo_cuidado(s, acao)
	if custo > 0 and s.saldo < custo:
		return "Saldo insuficiente (%s)." % Finance.formatar_moeda(custo, s.moeda)
	var delta_energia := int(dados["energia"])
	if delta_energia < 0 and s.energia < absi(delta_energia):
		return "Energia insuficiente."
	return ""


static func cuidar(s: GameState, acao: String) -> Array[String]:
	if not pode_cuidar(s, acao):
		return []
	preparar(s)
	var dados: Dictionary = CUIDADOS[acao]
	var eventos: Array[String] = []
	var custo := custo_cuidado(s, acao)
	if custo > 0:
		Banco.registrar(s, -custo, nome_cuidado(s, acao), "saude")
		eventos.append("banco_atualizado")
	s.energia = clampi(s.energia + int(dados["energia"]), 0, 100)
	s.humor = clampi(s.humor + int(dados["humor"]), 0, 100)
	s.estresse = clampi(s.estresse + int(dados["estresse"]), 0, 100)
	if acao == "terapia":
		s.saude["dias_burnout"] = maxi(0, int(s.saude.get("dias_burnout", 0)) - 1)
		s.saude["dias_avc"] = maxi(0, int(s.saude.get("dias_avc", 0)) - 1)
	var feitas: Array = s.saude.get("acoes_dia", [])
	feitas.append(acao)
	s.saude["acoes_dia"] = feitas
	var relato := str(dados["relato"])
	if acao == "pet":
		var e := efeito_pet(s)
		if not e.is_empty():
			relato = str(e["relato"])
	s.saude["ultimo_relato"] = relato
	eventos.append_array(Simulation.avancar_tempo(s, int(dados["minutos"])))
	eventos.append("saude_atualizada")
	return eventos


static func dias_atraso(s: GameState, conta: Dictionary) -> int:
	if conta.get("paga", false):
		return 0
	var vencimento := int(conta.get("vencimento", s.dia))
	var carencia := int(s.saude.get("carencia_contas_dia", 0))
	var referencia := maxi(vencimento, carencia) if carencia > 0 and vencimento < carencia else vencimento
	return maxi(0, s.dia - referencia)


static func maior_atraso_conta(s: GameState) -> int:
	var maior := 0
	for c in Banco.contas_abertas(s):
		maior = maxi(maior, dias_atraso(s, c))
	return maior


static func contas_vencidas(s: GameState) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for c in Banco.contas_abertas(s):
		if dias_atraso(s, c) > 0:
			lista.append(c)
	return lista


static func meta_aposentadoria(s: GameState) -> int:
	return s.aluguel * ALUGUEIS_APOSENTADORIA


static func dividas_restantes(s: GameState) -> int:
	var total := 0
	for d in s.dividas:
		total += maxi(0, int(d.get("restantes", 0)))
	return total


static func pode_aposentar(s: GameState) -> bool:
	if encerrado(s):
		return false
	return s.saldo >= meta_aposentadoria(s) and dividas_restantes(s) == 0 and contas_vencidas(s).is_empty()


static func aposentar(s: GameState) -> Array[String]:
	if not pode_aposentar(s):
		return []
	_encerrar(s, "aposentadoria", "APOSENTADORIA ANTECIPADA",
		"Você venceu o boleto. Sem dívidas, sem daily às 9h e com caixa para viver de juros — ou de projetos open source sem prazo.")
	return ["fim_de_jogo"]


static func registrar_entrega(s: GameState) -> void:
	preparar(s)
	s.saude["entregas_totais"] = int(s.saude.get("entregas_totais", 0)) + 1


## Chamado no fechamento de uma sprint. A demissão efetiva quando estiver em casa / ao dormir.
static func avaliar_sprint(s: GameState, bateu_meta: bool) -> void:
	preparar(s)
	if s.emprego.is_empty():
		return
	var confianca := int(s.trabalho.get("confianca", 60))
	if bateu_meta:
		s.humor = clampi(s.humor + 6, 0, 100)
		s.estresse = clampi(s.estresse - 5, 0, 100)
		if confianca >= CONFIANCA_RECUPERAR_PIP:
			s.trabalho["aviso_pip"] = false
	else:
		s.humor = clampi(s.humor - 4, 0, 100)
		s.estresse = clampi(s.estresse + 5, 0, 100)
		if confianca <= CONFIANCA_DEMISSAO:
			s.trabalho["demissao_pendente"] = true


static func efetivar_demissao(s: GameState) -> Array[String]:
	if s.emprego.is_empty():
		return []
	preparar(s)
	var empresa := str(s.emprego.get("empresa", "a empresa"))
	var cargo := str(s.emprego.get("cargo", "dev"))
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	var cand_id := str(s.emprego.get("candidatura", ""))
	Banco.encerrar_emprego(s)
	var c := ProcessoSeletivo.candidatura(s, cand_id)
	if not c.is_empty():
		c["etapa"] = "demitido"
		c["dia_resultado"] = s.dia
	s.emprego = {}
	s.trabalho["demissao_pendente"] = false
	s.trabalho["aviso_pip"] = false
	s.saude["demissoes"] = int(s.saude.get("demissoes", 0)) + 1
	s.estresse = clampi(s.estresse + 15, 0, 100)
	s.humor = clampi(s.humor - 15, 0, 100)
	ProcessoSeletivo.enviar_mensagem(s, Catalogo.assinatura(chefe, empresa),
		"Alinhamento de expectativas: desligamento",
		"Optamos por encerrar seu vínculo como %s. A cultura não deu match com suas entregas recentes. Seus dias trabalhados seguem garantidos no BoletoBank." % cargo)
	return ["demitido", "mensagem_nova", "banco_atualizado"]


## Avalia todas as consequências diárias ao acordar em um novo dia.
static func ao_dormir(s: GameState, apagou: bool) -> Array[String]:
	preparar(s)
	if encerrado(s):
		return []
	var eventos: Array[String] = []
	var inicio := int(s.saude.get("inicio_dia", 1))

	# 1. Qualidade do sono (estresse extremo causa insônia e reduz o alívio)
	if apagou:
		s.estresse = clampi(s.estresse + 6, 0, 100)
		s.humor = clampi(s.humor - 6, 0, 100)
	else:
		var alivio := 2 if s.estresse >= ESTRESSE_BURNOUT else 8
		s.estresse = clampi(s.estresse - alivio, 0, 100)
		if contas_vencidas(s).is_empty() and s.estresse < ESTRESSE_BURNOUT:
			s.humor = clampi(s.humor + 4, 0, 100)

	# 2. Efeito diário do pet (ou ausência dele)
	var pet := efeito_pet(s)
	if not pet.is_empty():
		s.humor = clampi(s.humor + int(pet["humor"]), 0, 100)
		s.estresse = clampi(s.estresse + int(pet["estresse"]), 0, 100)
		if int(pet["energia"]) != 0:
			s.energia = clampi(s.energia + int(pet["energia"]), 0, 100)
	else:
		s.humor = clampi(s.humor - (2 if s.estresse >= 40 else 1), 0, 100)

	# 3. Pressão emocional de contas vencidas
	var vencidas := contas_vencidas(s)
	if not vencidas.is_empty():
		s.estresse = clampi(s.estresse + mini(12, vencidas.size() * 4), 0, 100)
		s.humor = clampi(s.humor - 4, 0, 100)

	# 4. Feedback cruzado entre humor e estresse
	if s.humor <= 25:
		s.estresse = clampi(s.estresse + 5, 0, 100)
	if s.estresse >= 75:
		s.humor = clampi(s.humor - 6, 0, 100)

	# 5. PIP e demissão no emprego
	if not s.emprego.is_empty() and s.dia >= inicio:
		var confianca := int(s.trabalho.get("confianca", 60))
		if s.trabalho.get("demissao_pendente", false):
			eventos.append_array(efetivar_demissao(s))
		elif confianca <= CONFIANCA_PIP and not s.trabalho.get("aviso_pip", false):
			s.trabalho["aviso_pip"] = true
			var empresa := str(s.emprego.get("empresa", "Empresa"))
			var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
			ProcessoSeletivo.enviar_mensagem(s, Catalogo.assinatura(chefe, empresa),
				"Feedback urgente: plano de melhoria",
				"Sua confiança caiu para %d/100. Se fechar a sprint sem entregar e continuar abaixo de %d, o RH vai encerrar seu contrato." % [confianca, CONFIANCA_DEMISSAO + 1])
			eventos.append("aviso_demissao")
			eventos.append("mensagem_nova")
		elif confianca >= CONFIANCA_RECUPERAR_PIP and s.trabalho.get("aviso_pip", false):
			s.trabalho["aviso_pip"] = false

	# 6. Inadimplência -> Aviso de despejo -> Falência
	if s.dia >= inicio:
		var avisadas: Array = s.saude.get("aviso_contas", [])
		for c in vencidas:
			var atraso := dias_atraso(s, c)
			var cid := str(c.get("id", ""))
			if atraso >= DIAS_FALENCIA_CONTA:
				_encerrar(s, "falencia", "FALÊNCIA E DESPEJO",
					"A conta '%s' passou de %d dias em atraso. O proprietário trocou a fechadura e o BoletoBank bloqueou até seu café." % [str(c.get("nome", "Conta")), DIAS_FALENCIA_CONTA])
				eventos.append("fim_de_jogo")
				return eventos
			if atraso >= DIAS_AVISO_CONTA and not avisadas.has(cid):
				avisadas.append(cid)
				s.saude["aviso_contas"] = avisadas
				ProcessoSeletivo.enviar_mensagem(s, "BoletoBank · Cobrança",
					"Aviso final: conta em atraso",
					"'%s' está vencida há %d dias. Regularize antes de %d dias de atraso ou você perde a quitinete." % [str(c.get("nome", "Conta")), atraso, DIAS_FALENCIA_CONTA])
				eventos.append("aviso_falencia")
				eventos.append("mensagem_nova")

	# 7. Saúde crítica -> AVC / Burnout (com aviso prévio antes do colapso)
	if s.dia >= inicio:
		var dias_avc := int(s.saude.get("dias_avc", 0))
		if s.estresse >= ESTRESSE_AVC:
			dias_avc += 1
		elif s.estresse < ESTRESSE_ALERTA:
			dias_avc = maxi(0, dias_avc - 1)
		s.saude["dias_avc"] = dias_avc

		var dias_burnout := int(s.saude.get("dias_burnout", 0))
		var em_burnout := (s.estresse >= ESTRESSE_BURNOUT and s.humor <= HUMOR_BURNOUT) or s.humor <= HUMOR_COLAPSO
		if em_burnout:
			dias_burnout += 1
		elif s.humor >= 35 and s.estresse <= 70:
			dias_burnout = maxi(0, dias_burnout - 1)
		s.saude["dias_burnout"] = dias_burnout

		if dias_avc >= DIAS_LIMITE_SAUDE:
			_encerrar(s, "avc", "AVC POR ESTRESSE",
				"Três dias seguidos com o estresse no limite. A ambulância chegou antes do deploy em produção. Seu corpo puxou o freio de mão.")
			eventos.append("fim_de_jogo")
			return eventos
		if dias_burnout >= DIAS_LIMITE_SAUDE:
			_encerrar(s, "burnout", "BURNOUT TOTAL",
				"Você olhou para o monitor e o monitor olhou de volta — mas ninguém respondeu. O corpo pediu licença definitiva da carreira dev.")
			eventos.append("fim_de_jogo")
			return eventos

		if (s.estresse >= ESTRESSE_ALERTA or em_burnout) and int(s.saude.get("aviso_saude_dia", 0)) != s.dia:
			s.saude["aviso_saude_dia"] = s.dia
			eventos.append("alerta_saude")

	return eventos


static func risco_atual(s: GameState) -> Dictionary:
	preparar(s)
	var atraso := maior_atraso_conta(s)
	var dias_avc := int(s.saude.get("dias_avc", 0))
	var dias_burnout := int(s.saude.get("dias_burnout", 0))
	if dias_avc > 0 or s.estresse >= ESTRESSE_AVC:
		return {"nivel": "critico", "texto": "Risco de AVC (%d/%d dias) · baixe o estresse agora!" % [maxi(1, dias_avc), DIAS_LIMITE_SAUDE]}
	if dias_burnout > 0 or (s.estresse >= ESTRESSE_BURNOUT and s.humor <= HUMOR_BURNOUT) or s.humor <= HUMOR_COLAPSO:
		return {"nivel": "critico", "texto": "Risco de burnout (%d/%d dias) · descanse ou faça terapia." % [maxi(1, dias_burnout), DIAS_LIMITE_SAUDE]}
	if atraso >= DIAS_AVISO_CONTA:
		return {"nivel": "critico", "texto": "Boleto atrasado há %d dias · despejo em %d dias!" % [atraso, DIAS_FALENCIA_CONTA]}
	if not s.emprego.is_empty() and int(s.trabalho.get("confianca", 60)) <= CONFIANCA_PIP:
		return {"nivel": "alerta", "texto": "Confiança baixa (%d/100) · risco de demissão na review." % int(s.trabalho.get("confianca", 60))}
	if s.estresse >= ESTRESSE_ALERTA:
		return {"nivel": "alerta", "texto": "Estresse elevado (%d%%) · hora de desacelerar." % s.estresse}
	if atraso > 0:
		return {"nivel": "alerta", "texto": "Há conta vencida há %d dia(s) pressionando seu estresse." % atraso}
	if s.humor <= 30:
		return {"nivel": "alerta", "texto": "Humor baixo (%d%%) · saia um pouco da tela." % s.humor}
	return {"nivel": "ok", "texto": "Sinais vitais estáveis. Continue respirando fora do Slack."}


static func _encerrar(s: GameState, tipo: String, titulo: String, texto: String) -> void:
	preparar(s)
	var skills := 0
	for area in s.stacks:
		skills += int(s.stacks[area])
	s.fim_de_jogo = {
		"tipo": tipo,
		"titulo": titulo,
		"texto": texto,
		"dia": s.dia,
		"saldo": s.saldo,
		"moeda": s.moeda,
		"entregas": int(s.saude.get("entregas_totais", 0)),
		"demissoes": int(s.saude.get("demissoes", 0)),
		"skills": skills,
		"empresa": str(s.emprego.get("empresa", "")),
	}
