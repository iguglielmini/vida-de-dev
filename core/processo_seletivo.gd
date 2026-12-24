class_name ProcessoSeletivo
extends RefCounted
## Processo seletivo completo:
## candidatura → (empresa responde no tempo dela, ou some) → mensagem com teste (3 dias de prazo)
## → nota mínima por nível → convite na manhã seguinte → entrevista no próximo dia útil às 10h
## → proposta ou recusa. Reprovou, faltou ou perdeu o prazo: a mesma vaga só daqui a 30 dias.

const MINUTOS_POR_DIA := 24 * 60
const DIAS_PARA_REFAZER := 30
const DIAS_PARA_FAZER_TESTE := 3     # o teste vence às 23:00 do terceiro dia (contando o dia em que chegou)
const DIAS_ATE_SUMIR := 10           # ghosting: depois disso a vaga aparece como "sem resposta"
const HORA_CONVITE := 8 * 60         # o convite da entrevista chega às 8h do dia seguinte à aprovação
const HORA_ENTREVISTA := 10 * 60
const ABRE_ANTES := 15               # o link da chamada abre 15 minutos antes
const TOLERANCIA := 60               # e fecha 1 hora depois do horário marcado

const NOTA_MINIMA := {"junior": 60, "pleno": 75, "senior": 90}   # % de acertos no teste
const PERGUNTAS := {"junior": 5, "pleno": 8, "senior": 10}
## [proposta] tempo por pergunta: base + bônus da stack, menos se estiver sem energia.
const SEGUNDOS_BASE := 25
const SEGUNDOS_POR_PONTO_DE_STACK := 3
const PENALIDADE_CANSACO := 8
const ENERGIA_CANSADO := 30

## [proposta] entrevista: impressão começa em 50 e precisa chegar no mínimo do nível.
const IMPRESSAO_MINIMA := {"junior": 55, "pleno": 65, "senior": 75}
const IMPRESSAO_INICIAL := 50
const BONUS_FACULDADE := 5           # "passa fácil no filtro de RH"
const PENALIDADE_REMARCOU := 10
const NERVOSO_INICIAL := 25
const NERVOSO_CANSADO := 50
const NERVOSO_LIMITE := 80           # nervoso acima disso tira 10 de impressão no fim
const PERGUNTAS_ENTREVISTA := 7          # Entrevista V2 (ADR 0023): 2 comportamentais + 2 técnicas + 2 da segunda árvore + 1 de fechamento

## Etapas em que não dá para se candidatar de novo à mesma vaga.
const ATIVAS := ["enviada", "teste", "aprovada", "entrevista", "proposta"]


static func agora(s: GameState) -> int:
	return s.dia * MINUTOS_POR_DIA + s.minuto


@warning_ignore("integer_division")
static func dia_de(minuto_absoluto: int) -> int:
	return minuto_absoluto / MINUTOS_POR_DIA


static func formatar_momento(minuto_absoluto: int) -> String:
	var dia := dia_de(minuto_absoluto)
	return "%s, %s às %s" % [GameClock.nome_dia(dia), GameClock.formatar_data(dia), GameClock.formatar_hora(minuto_absoluto % MINUTOS_POR_DIA)]


## Próximo dia de segunda a sexta depois do dia dado.
static func proximo_dia_util(dia: int, pais: String = "") -> int:
	var d := dia + 1
	while not Feriados.dia_util(d, pais):
		d += 1
	return d


@warning_ignore("integer_division")
static func acertos_necessarios(nivel: String) -> int:
	var total: int = PERGUNTAS[nivel]
	return (total * NOTA_MINIMA[nivel] + 99) / 100


# ---------- Candidatura ----------

## A candidatura mais recente para uma vaga, ou vazio.
static func situacao(s: GameState, vaga_id: String) -> Dictionary:
	for i in range(s.candidaturas.size() - 1, -1, -1):
		if s.candidaturas[i]["vaga"] == vaga_id:
			return s.candidaturas[i]
	return {}


static func candidatura(s: GameState, id: String) -> Dictionary:
	for c in s.candidaturas:
		if c["id"] == id:
			return c
	return {}


static func dias_para_refazer(s: GameState, vaga_id: String) -> int:
	var c := situacao(s, vaga_id)
	if c.is_empty() or ATIVAS.has(c["etapa"]) or c["etapa"] == "sem_resposta":
		return 0
	return maxi(0, int(c["dia_resultado"]) + DIAS_PARA_REFAZER - s.dia)


static func pode_candidatar(s: GameState, vaga_id: String) -> bool:
	if s.emprego.get("vaga", "") == vaga_id:
		return false
	var c := situacao(s, vaga_id)
	if c.is_empty():
		return true
	if ATIVAS.has(c["etapa"]):
		return false
	return dias_para_refazer(s, vaga_id) == 0


## Quem levou ghosting pode tentar de novo na hora (a empresa nem lembra que você existe).
## Cada empresa responde no tempo dela (vaga["resposta"], em minutos) e algumas somem (vaga["ghosting"]).
static func candidatar(s: GameState, vaga: Dictionary, rng: RandomNumberGenerator = null) -> Array[String]:
	var eventos: Array[String] = []
	if not pode_candidatar(s, vaga["id"]):
		return eventos
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var resposta: Array = vaga.get("resposta", [180, 180])
	s.candidaturas.append({
		"id": _novo_id(s, "c"),
		"vaga": vaga["id"],
		"empresa": vaga["empresa"],
		"cargo": vaga["cargo"],
		"nivel": vaga["nivel"],
		"stack": vaga["stack"],
		"etapa": "enviada",
		"enviada_em": agora(s),
		"dia_envio": s.dia,
		"teste_em": agora(s) + rng.randi_range(int(resposta[0]), int(resposta[1])),
		"sem_resposta": rng.randf() < float(vaga.get("ghosting", 0.0)),
		"prazo": 0,
		"dia_resultado": 0,
		"remarcada": false,
		"condicoes": Contratacao.condicoes_da_vaga(vaga, s.regiao_grupo, s.regiao_lugar),
		# Anúncio "A combinar": o valor fica guardado, mas só aparece na proposta.
		"salario_oculto": bool(vaga.get("salario_oculto", false)),
	})
	eventos.append("candidatura_enviada")
	return eventos


## Chamado sempre que o tempo anda: manda testes e convites, vence prazos, marca faltas.
static func atualizar(s: GameState) -> Array[String]:
	var eventos: Array[String] = []
	var t := agora(s)
	for c in s.candidaturas:
		match c["etapa"]:
			"proposta":
				eventos.append_array(Contratacao.expirar(s, c))
			"enviada":
				if c.get("sem_resposta", false):
					if s.dia >= int(c.get("dia_envio", s.dia)) + DIAS_ATE_SUMIR:
						c["etapa"] = "sem_resposta"
						c["dia_resultado"] = s.dia
				elif t >= int(c.get("teste_em", 0)):
					c["etapa"] = "teste"
					c["prazo"] = (s.dia + DIAS_PARA_FAZER_TESTE - 1) * MINUTOS_POR_DIA + GameClock.FIM_DIA
					_mensagem_teste(s, c)
					eventos.append("mensagem_nova")
			"teste":
				if t > int(c["prazo"]):
					c["etapa"] = "expirada"
					c["dia_resultado"] = s.dia
					enviar_mensagem(s, "RH · " + c["empresa"], "Prazo do teste encerrado",
						"O prazo do teste para %s acabou. Vaga que espera é vaga que não existe. Você pode tentar de novo daqui a %d dias." % [c["cargo"], DIAS_PARA_REFAZER])
					eventos.append("mensagem_nova")
			"aprovada":
				# Saves antigos não têm convite_em: o convite sai na hora.
				if t >= int(c.get("convite_em", 0)):
					c["etapa"] = "entrevista"
					c["recrutador"] = sortear_recrutador(s, c)
					c["entrevista_em"] = proximo_dia_util(s.dia, Feriados.pais(s)) * MINUTOS_POR_DIA + HORA_ENTREVISTA
					_mensagem_convite(s, c)
					eventos.append("mensagem_nova")
			"entrevista":
				if not c.has("entrevista_em"):
					c["entrevista_em"] = proximo_dia_util(s.dia, Feriados.pais(s)) * MINUTOS_POR_DIA + HORA_ENTREVISTA
				if t > int(c["entrevista_em"]) + TOLERANCIA:
					c["etapa"] = "faltou"
					c["dia_resultado"] = s.dia
					enviar_mensagem(s, _de(c), "Você não apareceu na entrevista",
						"Esperamos você na chamada e você não entrou. Vamos seguir com outros candidatos. Dá para tentar de novo daqui a %d dias." % DIAS_PARA_REFAZER)
					eventos.append("mensagem_nova")
	return eventos


# ---------- Teste técnico ----------

## Monta o teste: perguntas sorteadas, alternativas embaralhadas e as ajudas da stack
## (cada ponto na stack elimina uma alternativa errada de uma pergunta, até metade do teste).
static func montar_teste(s: GameState, c: Dictionary, banco: Array, rng: RandomNumberGenerator) -> Dictionary:
	var nivel: String = c["nivel"]
	var stack: String = c["stack"]
	var sorteadas := BancoPerguntas.sortear(banco, stack, nivel, PERGUNTAS[nivel], rng)
	var ajudas := mini(int(s.stacks.get(stack, 0)), sorteadas.size() >> 1)
	var perguntas: Array = []
	for i in sorteadas.size():
		var p: Dictionary = sorteadas[i]
		var ordem := [0, 1, 2, 3]
		BancoPerguntas._embaralhar(ordem, rng)
		var opcoes: Array = []
		for k in ordem:
			opcoes.append(p["opcoes"][k])
		var correta := ordem.find(0)
		var eliminada := -1
		if i < ajudas:
			eliminada = (correta + 1 + rng.randi_range(0, 2)) % 4
		perguntas.append({
			"id": p["id"], "tipo": p["tipo"], "enunciado": p["enunciado"], "opcoes": opcoes,
			"correta": correta, "eliminada": eliminada, "explicacao": p["explicacao"],
		})
	return {
		"candidatura": c["id"],
		"perguntas": perguntas,
		"segundos": tempo_por_pergunta(s, stack),
		"necessarios": acertos_necessarios(nivel),
		"nota_minima": NOTA_MINIMA[nivel],
	}


static func tempo_por_pergunta(s: GameState, stack: String) -> int:
	var segundos := SEGUNDOS_BASE + SEGUNDOS_POR_PONTO_DE_STACK * int(s.stacks.get(stack, 0))
	if s.energia < ENERGIA_CANSADO:
		segundos -= PENALIDADE_CANSACO
	return maxi(segundos, 12)


static func registrar_resultado(s: GameState, id: String, acertos: int) -> Array[String]:
	var eventos: Array[String] = []
	var c := candidatura(s, id)
	if c.is_empty() or c["etapa"] != "teste":
		return eventos
	var total: int = PERGUNTAS[c["nivel"]]
	c["dia_resultado"] = s.dia
	c["acertos"] = acertos
	if acertos >= acertos_necessarios(c["nivel"]):
		c["etapa"] = "aprovada"
		c["convite_em"] = (s.dia + 1) * MINUTOS_POR_DIA + HORA_CONVITE
		enviar_mensagem(s, "RH · " + c["empresa"], "Você passou no teste!",
			"Parabéns, %s! Você acertou %d de %d no teste para %s. Amanhã cedo mandamos o convite da entrevista." % [s.nome, acertos, total, c["cargo"]])
		eventos.append("teste_aprovado")
	else:
		c["etapa"] = "reprovada"
		enviar_mensagem(s, "RH · " + c["empresa"], "Retorno do processo seletivo",
			"Agradecemos o interesse. Você acertou %d de %d, e a nota mínima era %d%%. Neste momento seguiremos com outros candidatos que se alinham melhor ao perfil da vaga. Dá para tentar de novo em %d dias." % [acertos, total, NOTA_MINIMA[c["nivel"]], DIAS_PARA_REFAZER])
		eventos.append("teste_reprovado")
	eventos.append("mensagem_nova")
	return eventos


# ---------- Entrevista ----------

## "cedo": ainda não abriu, "aberta": dá para entrar, "fechada": passou da tolerância.
static func janela_entrevista(s: GameState, c: Dictionary) -> String:
	if c.get("etapa", "") != "entrevista":
		return "fechada"
	var t := agora(s)
	var inicio := int(c["entrevista_em"])
	if t < inicio - ABRE_ANTES:
		return "cedo"
	if t > inicio + TOLERANCIA:
		return "fechada"
	return "aberta"


## Remarca uma vez para o próximo dia útil às 10h. Custa impressão na entrevista.
static func remarcar_entrevista(s: GameState, id: String) -> Array[String]:
	var eventos: Array[String] = []
	var c := candidatura(s, id)
	if c.is_empty() or c["etapa"] != "entrevista" or c.get("remarcada", false):
		return eventos
	c["remarcada"] = true
	c["entrevista_em"] = proximo_dia_util(dia_de(int(c["entrevista_em"])), Feriados.pais(s)) * MINUTOS_POR_DIA + HORA_ENTREVISTA
	enviar_mensagem(s, _de(c), "Entrevista remarcada",
		"Sem problemas, remarcamos para %s. O link da chamada está nesta mensagem. (Anotado aqui: remarcou.)" % formatar_momento(int(c["entrevista_em"])),
		{"tipo": "entrevista", "candidatura": c["id"]})
	eventos.append("mensagem_nova")
	return eventos


static func impressao_inicial(s: GameState, c: Dictionary) -> int:
	var valor := IMPRESSAO_INICIAL
	if s.origem == "faculdade":
		valor += BONUS_FACULDADE
	if c.get("remarcada", false):
		valor -= PENALIDADE_REMARCOU
	return valor


static func nervoso_inicial(s: GameState, c: Dictionary = {}) -> int:
	var base := NERVOSO_CANSADO if s.energia < ENERGIA_CANSADO else NERVOSO_INICIAL
	if c.has("recrutador"):
		base += int(Catalogo.recrutador(c["recrutador"])["nervoso"])
	return clampi(base, 0, 100)


## Rodízio: cada entrevista nova pega a próxima pessoa da lista (começando num ponto
## que depende da empresa), então duas entrevistas seguidas nunca têm a mesma pessoa.
static func sortear_recrutador(s: GameState, c: Dictionary) -> String:
	var feitas := 0
	for outra in s.candidaturas:
		if outra.has("recrutador") and outra != c:
			feitas += 1
	var n := Catalogo.RECRUTADORES.size()
	return Catalogo.RECRUTADORES[(str(c["empresa"]).length() + feitas) % n]["id"]


static func _de(c: Dictionary) -> String:
	return Catalogo.assinatura(Catalogo.recrutador(c.get("recrutador", "lia")), c["empresa"])


static func nota_final_entrevista(impressao: int, nervoso: int) -> int:
	return clampi(impressao - (10 if nervoso >= NERVOSO_LIMITE else 0), 0, 100)


static func registrar_entrevista(s: GameState, id: String, impressao: int, nervoso: int) -> Array[String]:
	var eventos: Array[String] = []
	var c := candidatura(s, id)
	if c.is_empty() or c["etapa"] != "entrevista":
		return eventos
	var nota := nota_final_entrevista(impressao, nervoso)
	c["dia_resultado"] = s.dia
	c["nota_entrevista"] = nota
	if nota >= IMPRESSAO_MINIMA[c["nivel"]]:
		c["etapa"] = "proposta"
		Contratacao.oferecer(s, c)
		eventos.append("entrevista_aprovada")
	else:
		c["etapa"] = "reprovada"
		enviar_mensagem(s, _de(c), "Retorno da entrevista",
			"Obrigado pela conversa. Decidimos seguir com outro perfil para %s neste momento. Seu currículo fica no nosso banco de talentos (que ninguém consulta). Dá para tentar de novo em %d dias." % [c["cargo"], DIAS_PARA_REFAZER])
		eventos.append("entrevista_reprovada")
	eventos.append("mensagem_nova")
	return eventos


# ---------- Mensagens ----------

static func enviar_mensagem(s: GameState, de: String, assunto: String, texto: String, acao := {}) -> void:
	s.mensagens.append({
		"id": _novo_id(s, "m"), "de": de, "assunto": assunto, "texto": texto,
		"dia": s.dia, "minuto": s.minuto, "lida": false, "acao": acao,
	})


static func excluir_mensagem(s: GameState, id: String) -> bool:
	for i in s.mensagens.size():
		if s.mensagens[i]["id"] == id:
			s.mensagens.remove_at(i)
			return true
	return false


static func nao_lidas(s: GameState) -> int:
	var n := 0
	for m in s.mensagens:
		if not m["lida"]:
			n += 1
	return n


## Lembretes ao acordar: testes abertos e entrevista hoje.
static func lembretes(s: GameState) -> Array[String]:
	var textos: Array[String] = []
	for c in s.candidaturas:
		if c["etapa"] == "proposta":
			textos.append("Proposta da %s: responda até %s." % [c["empresa"], formatar_momento(int(c.get("proposta", {}).get("prazo", 0)))])
		elif c["etapa"] == "teste":
			textos.append("Teste da %s aberto até %s." % [c["empresa"], formatar_momento(int(c["prazo"]))])
		elif c["etapa"] == "entrevista" and dia_de(int(c["entrevista_em"])) == s.dia:
			textos.append("Hoje às %s: entrevista na %s." % [GameClock.formatar_hora(int(c["entrevista_em"]) % MINUTOS_POR_DIA), c["empresa"]])
	return textos


static func _mensagem_teste(s: GameState, c: Dictionary) -> void:
	var nivel: String = c["nivel"]
	enviar_mensagem(s, "RH · " + c["empresa"], "Teste técnico: " + c["cargo"],
		"Olá, %s! Gostamos do seu perfil. Faça o teste técnico até %s. São %d perguntas e a nota mínima é %d%%. Boa sorte, e não vale pedir ajuda pro colega." % [
			s.nome, formatar_momento(int(c["prazo"])), PERGUNTAS[nivel], NOTA_MINIMA[nivel]],
		{"tipo": "teste", "candidatura": c["id"]})


static func _mensagem_convite(s: GameState, c: Dictionary) -> void:
	var r := Catalogo.recrutador(c["recrutador"])
	enviar_mensagem(s, _de(c), "Convite: entrevista para " + c["cargo"],
		"Oi, %s! Aqui é %s (%s, %s). Sua entrevista ficou para %s, por chamada de vídeo. O link abre 15 minutos antes. Se não puder, dá para remarcar uma vez." % [
			s.nome, r["nome"], r["cargo"], c["empresa"], formatar_momento(int(c["entrevista_em"]))],
		{"tipo": "entrevista", "candidatura": c["id"]})


static func _novo_id(s: GameState, prefixo: String) -> String:
	s.contador_ids += 1
	return "%s%d" % [prefixo, s.contador_ids]
