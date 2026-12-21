class_name GeradorVagas
extends RefCounted
## O Linkadão: todo dia nascem vagas novas, com a cara (e as red flags) das vagas de verdade.
## A geração é determinística por partida e dia (semente do save), então save e testes batem.
##
## Uma vaga tem os mesmos campos das de Catalogo.VAGAS (o ProcessoSeletivo usa só esses)
## e mais os do feed: tipo, local, descricao, beneficio, selos, candidatos, postada_dia, expira_dia.
##
## Desde o Linkadão V1 a empresa vem do catálogo fictício (CatalogoLinkadao), sempre da região
## do jogador. O setor da empresa escolhe o tipo (contrato, salário, resposta, ghosting) e os
## perfis dela escolhem a stack. A vaga guarda "empresa_id"; vagas antigas não têm e continuam valendo.

const MAXIMO_ABERTAS := 12
const VAGAS_NO_PRIMEIRO_DIA := 6
const DURACAO := [5, 12]             # dias que a vaga fica no ar
const CANDIDATOS_INICIAIS := [0, 30]
const CANDIDATOS_POR_DIA := [5, 60]

const NIVEIS := [["junior", 45], ["pleno", 35], ["senior", 20]]
const NOME_NIVEL := {"junior": "Júnior", "pleno": "Pleno", "senior": "Sênior"}
const SALARIO_NIVEL := {"junior": [0.40, 0.62], "pleno": [0.85, 1.10], "senior": [1.40, 1.80]}

const TITULOS := {
	"front": ["Front-end React", "Front-end Angular", "Front-end Vue", "Dev Web"],
	"back": ["Back-end Java", "Back-end Node", "Back-end Python", "Back-end Go", "Back-end .NET"],
	"mobile": ["Mobile React Native", "Mobile Flutter", "iOS Swift", "Android Kotlin"],
	"devops": ["DevOps", "SRE", "Engenharia de Plataforma", "Cloud AWS"],
	"dados": ["Engenharia de Dados", "Ciência de Dados", "Analista de BI"],
}
## Títulos que todo recrutador ama. Aparecem de vez em quando antes do cargo.
const TITULOS_FAMOSOS := ["Ninja", "Rockstar", "Jedi", "Unicórnio", "Guru", "Hacker do Bem"]

## Tipos de empresa: nome, contrato, prazos de resposta, chance de ghosting e frases do anúncio.
const TIPOS := {
	"startup": {
		"peso": 30, "nomes": ["%s", "%s.io", "%s App"], "contratos": ["PJ"], "salario": 0.95,
		"resposta": [60, 360], "ghosting": 0.25, "cores": ["8e5bd6", "e0475a", "f2c14e"],
		"escalas": ["Horário flexível (sempre online)", "Seg a sex, sábado em semana de entrega", "Sem horário fixo, com daily às 8h"],
		"frases": [
			"Somos uma startup Série A em hipercrescimento. O caixa dura 4 meses.",
			"Aqui você vai vestir a camisa. A camisa é tamanho único.",
			"Pagamos parte do salário em equity. A equity vale 0 por enquanto.",
			"Cultura de dono: você cuida de tudo, mas a empresa continua sendo do dono.",
		],
	},
	"banco": {
		"peso": 15, "nomes": ["Banco %s", "%s Bank", "Banco %s S.A."], "contratos": ["CLT"], "salario": 1.1,
		"resposta": [1440, 4320], "ghosting": 0.15, "cores": ["3f6fc4", "e07a2a", "3d3d4d"],
		"escalas": ["Seg a sex, plantão no fim de semana", "Seg a sex, 9h às 18h", "Híbrido 3x por semana (vai virar 5)"],
		"frases": [
			"Processo seletivo com 7 etapas, incluindo dinâmica de grupo com massinha.",
			"Ambiente seguro e estável. O sistema principal é de 1987.",
			"Você vai migrar o COBOL para a nuvem. Quem escreveu o COBOL se aposentou.",
		],
	},
	"consultoria": {
		"peso": 25, "nomes": ["%s Consultoria", "%s Solutions", "%s IT Services"], "contratos": ["PJ", "CLT"], "salario": 0.85,
		"resposta": [120, 1440], "ghosting": 0.35, "cores": ["2b9a68", "3f8fd6", "a8a8bc"],
		"escalas": ["Alocação no cliente, horário do cliente", "Seg a sex, banco de horas que nunca se paga", "Seg a sex, 9h às 18h"],
		"frases": [
			"Alocação imediata em grande cliente do setor. Que setor? Surpresa.",
			"Vaga para projeto de 3 meses que já está no 4º ano.",
			"Oportunidade de trabalhar com as maiores empresas do país, sem nunca saber o nome delas.",
		],
	},
	"bigtech": {
		"peso": 10, "nomes": ["%s", "%s Global", "%s Corp"], "contratos": ["CLT"], "salario": 1.35,
		"resposta": [2880, 7200], "ghosting": 0.3, "cores": ["e0475a", "3fa060", "3f8fd6"],
		"escalas": ["Remoto com fuso da Califórnia", "Híbrido, com crachá colorido", "Seg a sex, com almoço grátis e jantar no escritório"],
		"frases": [
			"Entrevista com 9 etapas, inclusive inverter uma árvore binária no quadro.",
			"Você vai impactar bilhões de usuários. O seu ticket vai ficar no backlog.",
			"Escritório com escorregador. Ninguém nunca usou.",
		],
	},
	"agencia": {
		"peso": 10, "nomes": ["Agência %s", "%s Digital", "%s Studio"], "contratos": ["PJ", "Freela fixo"], "salario": 0.75,
		"resposta": [60, 240], "ghosting": 0.2, "cores": ["f2c14e", "e0475a", "8e5bd6"],
		"escalas": ["Seg a sex, campanha no fim de semana", "Horário comercial (do cliente)", "Black Friday o ano inteiro"],
		"frases": [
			"O cliente quer o logo maior e o site pronto pra ontem.",
			"Ambiente criativo: o escopo muda toda reunião.",
			"Trabalho com grandes marcas. O pagamento é em visibilidade às vezes.",
		],
	},
	"agro": {
		"peso": 10, "nomes": ["%s Agro", "Agro%s", "%s do Campo"], "contratos": ["CLT"], "salario": 1.0,
		"resposta": [720, 2880], "ghosting": 0.1, "cores": ["3fa060", "6b3a1e", "f2c14e"],
		"escalas": ["Seg a sex, com safra no fim de semana", "Seg a sex, 7h às 16h", "Remoto, com visita à fazenda sem sinal"],
		"frases": [
			"O agro é tech. O wi-fi na fazenda, nem tanto.",
			"Sistema de rastreio de boi com mais uptime que o seu banco.",
			"Benefício: churrasco toda sexta e chapéu de couro.",
		],
	},
}
const PREFIXOS := ["Tech", "Code", "Byte", "Nuvem", "Data", "Pix", "Zap", "Cloud", "Fin", "Smart", "Logi", "Meta", "Giga", "Bit"]
const SUFIXOS := ["Norte", "Labs", "Hub", "ify", "Soft", "Pay", "Mind", "Forge", "Box", "Sertão", "Caju", "Tapioca", "Jangada", "Cuscuz", "Mandacaru", "Baião"]

## Frases que aparecem em qualquer anúncio.
const FRASES_GERAIS := [
	"Somos uma família! (Família não pede aumento.)",
	"Buscamos alguém apaixonado por desafios e por hora extra.",
	"Ambiente descontraído: temos puff, videogame e nenhum tempo pra usar.",
	"Trabalho sob pressão é diferencial. Pressão alta também.",
	"Valorizamos a proatividade: o PO não escreveu a história.",
	"Diferencial: resolver tudo sozinho e ainda sorrir na daily.",
	"Inglês fluente para falar com o time de Campina Grande.",
	"Vaga para ontem. Se der, para anteontem.",
	"Estamos contratando! #vemprotime #sextou #deployemprod",
	"Salário compatível com o mercado (de 2014).",
]
const REQUISITOS := {
	"junior": [
		"Júnior com 5 anos de experiência em uma tecnologia lançada há 2.",
		"Júnior que saiba Kubernetes, Kafka, React, Java e liderar o time.",
		"Primeiro emprego? Ótimo! Só precisamos de 3 anos de experiência.",
		"Júnior com perfil sênior e salário de estagiário.",
		"Conhecimento em 14 frameworks. Desejável: saber qual usar.",
	],
	"pleno": [
		"Pleno que faz o trabalho de sênior pelo salário de júnior.",
		"Pleno autônomo, que não precisa de ajuda (não vai ter).",
		"Pleno para manter o legado que o sênior deixou ao sair.",
		"Domínio de testes. Os testes atuais estão todos com skip.",
	],
	"senior": [
		"Sênior para mentorar 8 estagiários e entregar o projeto sozinho.",
		"Sênior que também seja Tech Lead, Scrum Master e suporte N1.",
		"Sênior com 10 anos de experiência em IA generativa.",
		"Sênior para apagar incêndio. O extintor é você.",
	],
}
const BENEFICIOS := [
	"Benefícios: vale-coxinha e day off no aniversário (se cair num domingo).",
	"Benefícios: plano de saúde e plano de carreira (só no PowerPoint).",
	"Benefícios: Gympass, que você não vai ter tempo de usar.",
	"Benefícios: café à vontade e fruta na terça.",
	"Benefícios: bônus por resultado. O resultado nunca vem.",
	"Benefícios: notebook de 2016 e uma caneca com o logo.",
	"Benefícios: VR de R$ 15 por dia e muito amor.",
	"Benefícios: happy hour obrigatório às sextas.",
]
## Selos do feed. "urgente" faz o RH responder mais rápido; "familia" aumenta o ghosting.
const SELOS := [["Promovida", 0.2], ["Candidatura simplificada", 0.4], ["Contratação urgente", 0.15], ["Recrutador ativo", 0.2]]
const CHANCE_SALARIO_OCULTO := 0.25
const CHANCE_TITULO_FAMOSO := 0.15


static func rng_do_dia(s: GameState, extra := 0) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s.semente, s.dia, extra])
	return rng


## Primeiro dia da partida: o feed já começa com algumas vagas.
static func preencher_inicio(s: GameState) -> void:
	var rng := rng_do_dia(s)
	for i in VAGAS_NO_PRIMEIRO_DIA:
		s.vagas.append(gerar(s, rng))


## Virada do dia: vagas velhas saem, as que ficam ganham candidatos, nascem vagas novas.
static func novo_dia(s: GameState) -> Array[String]:
	var eventos: Array[String] = []
	var rng := rng_do_dia(s)
	var ficam: Array[Dictionary] = []
	for v in s.vagas:
		if int(v["expira_dia"]) >= s.dia or _tem_candidatura_ativa(s, v["id"]):
			v["candidatos"] = int(v["candidatos"]) + rng.randi_range(CANDIDATOS_POR_DIA[0], CANDIDATOS_POR_DIA[1])
			ficam.append(v)
	s.vagas = ficam
	var lugar := Catalogo.lugar(s.regiao_grupo, s.regiao_lugar)
	var novas := rng.randi_range(1, 3) + (1 if int(lugar["vagas"]) >= 70 else 0)
	novas = mini(novas, MAXIMO_ABERTAS - s.vagas.size())
	for i in maxi(novas, 0):
		s.vagas.append(gerar(s, rng))
	if novas > 0:
		eventos.append("vagas_novas")
	return eventos


static func novas_hoje(s: GameState) -> int:
	var n := 0
	for v in s.vagas:
		if int(v["postada_dia"]) == s.dia:
			n += 1
	return n


static func vaga(s: GameState, id: String) -> Dictionary:
	for v in s.vagas:
		if v["id"] == id:
			return v
	return Catalogo.vaga(id)


static func gerar(s: GameState, rng: RandomNumberGenerator) -> Dictionary:
	var catalogo := CatalogoLinkadao.para_grupo(s.regiao_grupo)
	var empresa: Dictionary = _um(rng, catalogo) if not catalogo.is_empty() else {}
	var tipo_id := CatalogoLinkadao.tipo_da_empresa(empresa) if not empresa.is_empty() \
		else _sortear_peso(rng, TIPOS.keys().map(func(k): return [k, TIPOS[k]["peso"]]))
	var tipo: Dictionary = TIPOS[tipo_id]
	var nivel := _sortear_peso(rng, NIVEIS)
	var stacks: Array = CatalogoLinkadao.stacks_da_empresa(empresa) if not empresa.is_empty() else TITULOS.keys()
	var stack: String = _um(rng, stacks)
	var cargo := "%s %s" % [_um(rng, TITULOS[stack]), NOME_NIVEL[nivel]]
	if rng.randf() < CHANCE_TITULO_FAMOSO:
		cargo = _um(rng, TITULOS_FAMOSOS) + " " + cargo

	var lugar := Catalogo.lugar(s.regiao_grupo, s.regiao_lugar)
	var modalidade := "remoto"
	var local := "Remoto"
	if rng.randi_range(0, 99) >= int(lugar["remoto"]):
		var presencial := rng.randf() < 0.4
		modalidade = "presencial" if presencial else "híbrido"
		local = "%s em %s" % ["Presencial" if presencial else "Híbrido", s.regiao_lugar]
	var contrato := "%s %s" % [_um(rng, tipo["contratos"]), modalidade]

	var faixa: Array = SALARIO_NIVEL[nivel]
	var salario := snappedf(rng.randf_range(faixa[0], faixa[1]) * float(tipo["salario"]), 0.01)

	var frases: Array = [_um(rng, tipo["frases"]), _um(rng, FRASES_GERAIS)]
	var selos: Array = []
	for selo in SELOS:
		if rng.randf() < float(selo[1]):
			selos.append(selo[0])

	var resposta: Array = tipo["resposta"].duplicate()
	var ghosting := float(tipo["ghosting"])
	if selos.has("Contratação urgente"):
		resposta = [maxi(30, int(resposta[0]) >> 1), maxi(60, int(resposta[1]) >> 1)]
	if str(frases[1]).begins_with("Somos uma família"):
		ghosting += 0.1

	var nome := _nome_empresa(rng, tipo)
	var cor: String = _um(rng, tipo["cores"])
	if not empresa.is_empty():
		nome = str(empresa["nome_ficticio"])
		cor = str(CatalogoLinkadao.identidade(empresa["id_proposto"]).get("cor", cor))
	return {
		"id": _novo_id(s),
		"empresa": nome,
		"empresa_id": str(empresa.get("id_proposto", "")),
		"tipo": tipo_id,
		"cor": cor,
		"cargo": cargo,
		"contrato": contrato,
		"dias_de_trabalho": [1, 2, 3, 4, 5],
		"pagamento": "clt" if contrato.begins_with("CLT") else _um(rng, ["dia_10", "quinto_util"]),
		"local": local,
		"nivel": nivel,
		"stack": stack,
		"salario": salario,
		"salario_oculto": rng.randf() < CHANCE_SALARIO_OCULTO,
		"escala": _um(rng, tipo["escalas"]),
		"requisito": _um(rng, REQUISITOS[nivel]),
		"descricao": frases,
		"beneficio": _um(rng, BENEFICIOS),
		"selos": selos,
		"candidatos": rng.randi_range(CANDIDATOS_INICIAIS[0], CANDIDATOS_INICIAIS[1]),
		"postada_dia": s.dia,
		"expira_dia": s.dia + rng.randi_range(DURACAO[0], DURACAO[1]),
		"resposta": resposta,
		"ghosting": minf(ghosting, 0.6),
	}


static func _nome_empresa(rng: RandomNumberGenerator, tipo: Dictionary) -> String:
	var base: String = _um(rng, PREFIXOS) + _um(rng, SUFIXOS)
	return str(_um(rng, tipo["nomes"])) % base


static func _tem_candidatura_ativa(s: GameState, vaga_id: String) -> bool:
	var c := ProcessoSeletivo.situacao(s, vaga_id)
	return not c.is_empty() and ProcessoSeletivo.ATIVAS.has(c["etapa"])


static func _um(rng: RandomNumberGenerator, lista: Array) -> Variant:
	return lista[rng.randi_range(0, lista.size() - 1)]


## lista de [valor, peso]
static func _sortear_peso(rng: RandomNumberGenerator, lista: Array) -> String:
	var total := 0
	for item in lista:
		total += int(item[1])
	var alvo := rng.randi_range(0, total - 1)
	for item in lista:
		alvo -= int(item[1])
		if alvo < 0:
			return item[0]
	return lista[0][0]


static func _novo_id(s: GameState) -> String:
	s.contador_ids += 1
	return "v%d" % s.contador_ids
