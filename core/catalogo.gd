class_name Catalogo
extends RefCounted
## Dados fixos do jogo: opções de personagem, pets, origens e regiões.
## Números de equilíbrio marcados com [proposta] ainda vão ser calibrados em teste.

# ---------- Personagem ----------
const SEXOS := [["m", "Masculino"], ["f", "Feminino"]]
const CORPOS := [["magro", "Magro"], ["medio", "Médio"], ["musculoso", "Musculoso"], ["gordo", "Gordo"]]
const ALTURAS := [["baixo", "Baixo"], ["medio", "Médio"], ["alto", "Alto"]]
const CABELOS := [["baguncado", "Bagunçado"], ["longo", "Comprido"], ["cacheado", "Cacheado"], ["raspado", "Raspado"]]
const CABELOS_FEMININOS := [["liso", "Liso"], ["ondas", "Ondas"], ["chanel", "Chanel"], ["rabo", "Rabo"], ["franja", "Franja"], ["cacheado", "Cacheado"]]
const PELES := [["f2d0b0", "Pele clara"], ["f2b48a", "Pele média clara"], ["e9a070", "Pele média"], ["c08552", "Pele morena"], ["8a5a3a", "Pele marrom"], ["5a3a24", "Pele escura"]]
const CORES_CABELO := [["1a1423", "Preto"], ["3b2418", "Castanho escuro"], ["6b3a1e", "Castanho"], ["c0652a", "Ruivo"], ["e8c060", "Loiro"], ["a8a8bc", "Grisalho"]]
const PECAS := [["moletom", "Moletom"], ["camisa", "Camisa"]]
const CORES_ROUPA := [["e0475a", "Vermelho"], ["3f8fd6", "Azul"], ["3fa060", "Verde"], ["8e5bd6", "Roxo"], ["f2c14e", "Amarelo"], ["3d3d4d", "Grafite"]]
const CORES_CALCA := [["34508a", "Jeans"], ["2a2a35", "Preta"], ["8a7a5a", "Bege"], ["5a6a4a", "Verde oliva"]]


static func cabelos_de(sexo: String) -> Array:
	return CABELOS_FEMININOS if sexo == "f" else CABELOS


static func personagem_padrao() -> Dictionary:
	return {
		"nome": "Dev", "sexo": "m", "corpo": "medio", "altura": "medio",
		"pele": "f2b48a", "cabelo": "baguncado", "cor_cabelo": "3b2418",
		"oculos": false, "barba": false,
		"peca": "moletom", "cor_roupa": "e0475a", "cor_calca": "34508a",
	}


# ---------- Pets ----------
const TIPOS_PET := [["nenhum", "Sem pet"], ["peixe", "Peixe"], ["gato", "Gato"], ["cachorro", "Cachorro"]]
const RACAS := {
	"peixe": [
		{"id": "peixe", "nome": "Peixinho", "traco": "Pouca manutenção. +1 de humor por dia e um aquário pra olhar no meio do bug."},
	],
	"gato": [
		{"id": "laranja", "nome": "Laranja", "traco": "Mais humor, mas dorme no teclado e já fez commit sozinho."},
		{"id": "frajola", "nome": "Frajola", "traco": "Aparece de surpresa nas calls e rouba a cena. Mais humor."},
		{"id": "siames", "nome": "Siamês", "traco": "Mia alto na daily. Mais humor, menos concentração."},
		{"id": "persa", "nome": "Persa", "traco": "Precisa de escova todo dia. Muito humor, menos energia."},
	],
	"cachorro": [
		{"id": "caramelo", "nome": "Caramelo", "traco": "Vira-lata raiz. Pede passeio 2x ao dia e faz amizade no parque."},
		{"id": "pug", "nome": "Pug", "traco": "Ronca nas calls. Mais humor, passeios curtos."},
		{"id": "golden", "nome": "Golden", "traco": "Amigo de todo mundo. O passeio rende contatos e indicação de vaga."},
		{"id": "salsicha", "nome": "Salsicha", "traco": "Late pro entregador em toda reunião. Mais humor, menos paciência do chefe."},
	],
}
const EXEMPLO_NOME_PET := {"peixe": "Ex.: Nemo", "gato": "Ex.: Bug", "cachorro": "Ex.: Deploy"}


static func raca(tipo: String, id: String) -> Dictionary:
	for r in RACAS.get(tipo, []):
		if r["id"] == id:
			return r
	return {}


## Texto curto do pet para resumos. Pet vazio = sem pet.
static func descrever_pet(pet: Dictionary) -> String:
	if pet.is_empty():
		return "Sem pet"
	var r := raca(pet["tipo"], pet["raca"])
	var nome: String = pet.get("nome", "")
	if nome.is_empty() or nome == r.get("nome", ""):
		return str(r.get("nome", ""))
	return "%s, %s" % [nome, str(r.get("nome", "")).to_lower()]


# ---------- Origens ----------
## [proposta] dívidas em reais para a Paraíba. Em outras regiões a parcela acompanha o custo de vida.
const ORIGENS := {
	"faculdade": {
		"nome": "Faculdade", "tempo": "4 anos de curso",
		"pros": ["Teoria e algoritmos", "Rede de contatos", "Passa fácil no filtro de RH"],
		"contras": ["Começa com dívida estudantil"],
		"frase": "\"Pra que serve cálculo 3?\" Você ainda não sabe.",
		"divida": {"nome": "Financiamento estudantil", "parcela": 30000, "vezes": 24},
		"stacks": {"back": 2, "dados": 1},
	},
	"bootcamp": {
		"nome": "Bootcamp", "tempo": "6 meses intensivos",
		"pros": ["Prática e projetos prontos", "Portfólio no GitHub"],
		"contras": ["Pouca teoria", "Parcela do curso por 1 ano"],
		"frase": "Prometeram emprego em 3 meses. Prometeram.",
		"divida": {"nome": "Parcela do bootcamp", "parcela": 25000, "vezes": 12},
		"stacks": {"front": 2, "back": 1},
	},
	"autodidata": {
		"nome": "Autodidata", "tempo": "Tutoriais de madrugada",
		"pros": ["Começa sem dívida", "Resiliência alta", "Se vira com qualquer stack"],
		"contras": ["\"Cadê o diploma?\" no RH"],
		"frase": "Formado na Universidade do Vídeo das 3 da manhã.",
		"divida": {},
		"stacks": {"front": 1, "back": 1, "devops": 1},
	},
}
const ORDEM_ORIGENS := ["faculdade", "bootcamp", "autodidata"]


# ---------- Regiões ----------
## custo, vagas e remoto vão de 0 a 100. salario_pleno em centavos da moeda local.
const REGIOES := {
	"brasil": {
		"nome": "Brasil", "idioma": "Português", "moeda": "R$",
		"aluguel_base": 65000, "custo_base": 40,
		"lugares": [
			{"nome": "São Paulo", "salario_pleno": 1100000, "custo": 90, "vagas": 95, "remoto": 55, "piada": "Muita vaga, muito trânsito. A daily começa no carro."},
			{"nome": "Rio de Janeiro", "salario_pleno": 950000, "custo": 80, "vagas": 70, "remoto": 50, "piada": "Home office com vista. Mas a internet cai quando chove."},
			{"nome": "Minas Gerais", "salario_pleno": 850000, "custo": 60, "vagas": 65, "remoto": 55, "piada": "Pão de queijo na sprint review. Moral alta."},
			{"nome": "Paraná", "salario_pleno": 880000, "custo": 60, "vagas": 60, "remoto": 50, "piada": "Frio bom pra codar. Café obrigatório."},
			{"nome": "Santa Catarina", "salario_pleno": 920000, "custo": 70, "vagas": 60, "remoto": 55, "piada": "Polo de startups. Muito pitch no happy hour."},
			{"nome": "Rio Grande do Sul", "salario_pleno": 840000, "custo": 60, "vagas": 50, "remoto": 50, "piada": "Chimarrão na daily. Ninguém fala, todo mundo concorda."},
			{"nome": "Distrito Federal", "salario_pleno": 1050000, "custo": 85, "vagas": 55, "remoto": 40, "piada": "Muito concurso. O chefe pode ser o governo."},
			{"nome": "Pernambuco", "salario_pleno": 780000, "custo": 50, "vagas": 55, "remoto": 60, "piada": "Porto Digital. Tem evento de tech toda semana."},
			{"nome": "Paraíba", "salario_pleno": 700000, "custo": 40, "vagas": 35, "remoto": 70, "piada": "Custo baixo e praia. Trabalho remoto rende mais."},
			{"nome": "Ceará", "salario_pleno": 720000, "custo": 45, "vagas": 45, "remoto": 65, "piada": "Ninguém marca reunião depois do pôr do sol na praia."},
			{"nome": "Bahia", "salario_pleno": 740000, "custo": 50, "vagas": 45, "remoto": 60, "piada": "O deploy sai, mas sem pressa."},
			{"nome": "Amazonas", "salario_pleno": 760000, "custo": 50, "vagas": 35, "remoto": 60, "piada": "Zona Franca. Hardware barato, calor caro."},
		],
	},
	"latam": {
		"nome": "América Latina", "idioma": "Espanhol", "moeda": "US$",
		"aluguel_base": 30000, "custo_base": 50,
		"lugares": [
			{"nome": "Argentina", "salario_pleno": 220000, "custo": 45, "vagas": 55, "remoto": 80, "piada": "Salário em dólar vale ouro. A inflação muda o cardápio."},
			{"nome": "Chile", "salario_pleno": 280000, "custo": 70, "vagas": 55, "remoto": 60, "piada": "Mercado estável. Reuniões em espanhol rápido."},
			{"nome": "Colômbia", "salario_pleno": 230000, "custo": 50, "vagas": 55, "remoto": 70, "piada": "Café de verdade. Energético pra quê?"},
			{"nome": "México", "salario_pleno": 260000, "custo": 55, "vagas": 70, "remoto": 65, "piada": "Perto dos EUA. Muita vaga com fuso amigo."},
			{"nome": "Uruguai", "salario_pleno": 270000, "custo": 70, "vagas": 40, "remoto": 70, "piada": "Tranquilo. O incidente de produção espera o mate."},
		],
	},
	"eua": {
		"nome": "EUA", "idioma": "Inglês", "moeda": "US$",
		"aluguel_base": 150000, "custo_base": 70,
		"lugares": [
			{"nome": "Califórnia", "salario_pleno": 1100000, "custo": 100, "vagas": 95, "remoto": 45, "piada": "Salário alto, aluguel mais alto. Todo mundo tem uma startup."},
			{"nome": "Washington", "salario_pleno": 1050000, "custo": 90, "vagas": 80, "remoto": 45, "piada": "Chove muito. Ótimo pra ficar em casa codando."},
			{"nome": "Nova York", "salario_pleno": 1000000, "custo": 100, "vagas": 85, "remoto": 40, "piada": "Fintech em todo prédio. O café custa 8 dólares."},
			{"nome": "Texas", "salario_pleno": 900000, "custo": 65, "vagas": 80, "remoto": 45, "piada": "Sem imposto estadual. O churrasco compensa o calor."},
			{"nome": "Flórida", "salario_pleno": 820000, "custo": 70, "vagas": 60, "remoto": 55, "piada": "Remoto na praia. Furacão derruba a VPN."},
		],
	},
	"europa": {
		"nome": "Europa", "idioma": "Vários", "moeda": "€",
		"aluguel_base": 70000, "custo_base": 60,
		"lugares": [
			{"nome": "Portugal", "salario_pleno": 280000, "custo": 60, "vagas": 60, "remoto": 60, "piada": "Mesma língua, outro sotaque. O chefe diz \"fixe\"."},
			{"nome": "Espanha", "salario_pleno": 320000, "custo": 65, "vagas": 60, "remoto": 55, "piada": "Siesta não é oficial no código. Mas tentam."},
			{"nome": "Alemanha", "salario_pleno": 550000, "custo": 75, "vagas": 80, "remoto": 45, "piada": "Tudo documentado. Até a pausa do café."},
			{"nome": "Holanda", "salario_pleno": 520000, "custo": 80, "vagas": 70, "remoto": 50, "piada": "Bicicleta até o escritório. Feedback direto demais."},
			{"nome": "Irlanda", "salario_pleno": 580000, "custo": 85, "vagas": 75, "remoto": 45, "piada": "Sede das big techs. Chove e o salário sobe."},
			{"nome": "Polônia", "salario_pleno": 360000, "custo": 50, "vagas": 65, "remoto": 60, "piada": "Muito outsourcing. Fuso bom pro Brasil."},
		],
	},
}
const ORDEM_REGIOES := ["brasil", "latam", "eua", "europa"]


static func lugar(grupo: String, nome: String) -> Dictionary:
	for l in REGIOES[grupo]["lugares"]:
		if l["nome"] == nome:
			return l
	return REGIOES[grupo]["lugares"][0]


## Aluguel da quitinete: o valor base da região ajustado pelo custo de vida, arredondado de 10 em 10.
static func aluguel(grupo: String, nome_lugar: String) -> int:
	var r: Dictionary = REGIOES[grupo]
	var valor := float(r["aluguel_base"]) * float(lugar(grupo, nome_lugar)["custo"]) / float(r["custo_base"])
	return roundi(valor / 1000.0) * 1000


## [proposta] começa com cerca de 2,3 aluguéis no bolso, arredondado de 100 em 100.
static func saldo_inicial(valor_aluguel: int) -> int:
	return roundi(valor_aluguel * 2.3 / 10000.0) * 10000


## [proposta] a parcela da dívida acompanha o custo de vida da região (base: aluguel de R$ 650).
static func parcela_na_regiao(parcela_base: int, valor_aluguel: int) -> int:
	return roundi(parcela_base * float(valor_aluguel) / 65000.0 / 1000.0) * 1000


# ---------- Vagas ----------
## salario: fração do salário de pleno da região. stack: front, back, mobile, devops, dados.
## resposta: [mínimo, máximo] em minutos de jogo até o RH mandar o teste. ghosting: chance de sumir.
## [proposta] júnior de 45% a 60% do pleno, sênior 160%.
const VAGAS := [
	{"id": "technorte_jr", "resposta": [240, 480], "ghosting": 0.1, "empresa": "TechNorte", "cargo": "Júnior Java", "contrato": "CLT presencial", "nivel": "junior", "stack": "back", "salario": 0.45,
		"escala": "Seg a sex, 9h às 18h", "requisito": "Alocação imediata no cliente. Que cliente? Surpresa."},
	{"id": "kaboom_jr", "resposta": [60, 120], "ghosting": 0.25, "empresa": "Kaboom Labs", "cargo": "Júnior React", "contrato": "PJ remoto", "nivel": "junior", "stack": "front", "salario": 0.53,
		"escala": "Sábado em semana de entrega", "requisito": "Ambiente jovem, ping-pong e salário em equity."},
	{"id": "itaqua_jr", "resposta": [2880, 4320], "ghosting": 0.2, "empresa": "Banco Itaquá", "cargo": "Júnior Backend", "contrato": "CLT híbrido", "nivel": "junior", "stack": "back", "salario": 0.6,
		"escala": "Seg a sex, plantão no domingo", "requisito": "Exige 3 anos de experiência. Para júnior."},
	{"id": "zapfood_pl", "resposta": [120, 360], "ghosting": 0.15, "empresa": "ZapFood", "cargo": "Pleno Mobile", "contrato": "PJ remoto", "nivel": "pleno", "stack": "mobile", "salario": 1.0,
		"escala": "Horário flexível", "requisito": "Flexível quer dizer online no Slack 24 horas."},
	{"id": "datacaju_pl", "resposta": [1440, 1800], "ghosting": 0.1, "empresa": "DataCaju", "cargo": "Pleno Dados", "contrato": "CLT híbrido", "nivel": "pleno", "stack": "dados", "salario": 0.95,
		"escala": "Seg a sex, 8h às 17h", "requisito": "Dashboard pronto ontem. O dado chega amanhã."},
	{"id": "nuvem_sr", "resposta": [1440, 2880], "ghosting": 0.1, "empresa": "Nuvem Sertaneja", "cargo": "Sênior DevOps", "contrato": "CLT remoto", "nivel": "senior", "stack": "devops", "salario": 1.6,
		"escala": "Plantão a cada 15 dias", "requisito": "Kubernetes, Terraform e ler a mente do PO."},
]


static func vaga(id: String) -> Dictionary:
	for v in VAGAS:
		if v["id"] == id:
			return v
	return {}


static func salario_da_vaga(v: Dictionary, grupo: String, nome_lugar: String) -> int:
	var pleno: int = lugar(grupo, nome_lugar)["salario_pleno"]
	return roundi(pleno * float(v["salario"]) / 10000.0) * 10000


## Contraponto ao anúncio: o custo de trabalhar ali, contado com sátira.
## Texto de apresentação derivado da vaga, sem adicionar campos ao save.
const LADO_NEGATIVO_VAGAS := {
	"technorte_jr": "Dois chefes: o da consultoria cobra, o do cliente cobra de novo.",
	"kaboom_jr": "O sábado é da empresa. A equity ainda é imaginária.",
	"itaqua_jr": "Seu domingo vira plantão. O banco de horas vira lenda.",
	"zapfood_pl": "Você escolhe o horário. O chefe escolhe todos eles.",
	"datacaju_pl": "Sem dados, mas com cobrança. O dashboard é uma obra de ficção.",
	"nuvem_sr": "Seu sono depende de um servidor que ninguém sabe reiniciar.",
}
const LADO_NEGATIVO_TIPOS := {
	"startup": [
		"Equipe enxuta: três cargos, um salário e nenhum fim de semana.",
		"O prazo é amanhã. O escopo muda hoje à noite.",
		"Cultura de dono: o problema é seu, o lucro é deles.",
	],
	"banco": [
		"Seu código espera seis aprovações. O prazo não espera nenhuma.",
		"O legado é patrimônio histórico. Você é a equipe de restauração.",
		"Cada correção pede uma reunião. Cada reunião gera outro erro.",
	],
	"consultoria": [
		"Dois chefes disputam sua agenda. Nenhum disputa te dar aumento.",
		"O cliente muda o escopo. Você muda a hora de ir embora.",
		"Vendem suas oito horas para três projetos. A conta sobra pra você.",
	],
	"bigtech": [
		"Seu impacto é global. Sua promoção está em análise desde março.",
		"O jantar é grátis porque esperam que você ainda esteja lá.",
		"Reunião em três fusos. Seu sono não entrou no planejamento.",
	],
	"agencia": [
		"O cliente pede só um ajuste. Pela décima sétima vez hoje.",
		"A campanha estreia amanhã. A aprovação chega depois de amanhã.",
		"Urgência do cliente vira hora extra. O pagamento não acompanha.",
	],
	"agro": [
		"A safra não para. Seu plantão também não.",
		"Produção caiu no campo. O sinal do celular caiu junto.",
		"Visita à fazenda: quatro horas de estrada para reiniciar o roteador.",
	],
	"geral": [
		"O banco de horas aceita depósitos. Saques seguem indisponíveis.",
		"Toda demanda é urgente. Seu aumento pode esperar.",
		"A reunião acaba às seis. Seu trabalho começa quando ela termina.",
	],
}


static func lado_negativo_da_vaga(v: Dictionary) -> String:
	var id := str(v.get("id", ""))
	if LADO_NEGATIVO_VAGAS.has(id):
		return str(LADO_NEGATIVO_VAGAS[id])
	var frases: Array = LADO_NEGATIVO_TIPOS.get(str(v.get("tipo", "geral")), LADO_NEGATIVO_TIPOS["geral"])
	# A mesma vaga mantém a mesma piada ao reabrir o app ou carregar a partida.
	return str(frases[posmod(hash(id), frases.size())])


# ---------- Quem entrevista ----------
## Cada entrevista sorteia quem está do outro lado da chamada (em rodízio, para não repetir).
## aparencia: mesmo formato do personagem (desenhado pelo BonecoDev).
## nervoso: quanto essa pessoa mexe no seu nervoso logo de cara.
const RECRUTADORES := [
	{"id": "lia", "nome": "Lia", "cargo": "RH", "nervoso": 0,
		"aparencia": {"sexo": "f", "corpo": "medio", "altura": "medio", "pele": "c08552", "cabelo": "longo", "cor_cabelo": "1a1423", "oculos": true, "barba": false, "peca": "moletom", "cor_roupa": "2a9d8f", "cor_calca": "34508a"},
		"saudacao": "Oi, %s! Tá me ouvindo? Ótimo. Vou te fazer umas perguntas rapidinhas.",
		"aprovado": "Adorei a conversa! Te mando o retorno por mensagem em breve. (Spoiler: é bom.)",
		"reprovado": "Obrigada pelo seu tempo! Qualquer novidade a gente avisa. (Ela não vai avisar.)"},
	{"id": "davi", "nome": "Davi", "cargo": "Tech Lead", "nervoso": 5,
		"aparencia": {"sexo": "m", "corpo": "medio", "altura": "alto", "pele": "f2b48a", "cabelo": "baguncado", "cor_cabelo": "3b2418", "oculos": false, "barba": true, "peca": "camisa", "cor_roupa": "3f8fd6", "cor_calca": "2a2a35"},
		"saudacao": "E aí, %s. Sou o Davi, Tech Lead. Tô entre dois deploys, então vamos direto ao ponto.",
		"aprovado": "Curti. Acho que você aguenta o nosso legado. O RH te chama.",
		"reprovado": "Valeu pelo papo. Preciso voltar pro incidente. O RH te dá um retorno."},
	{"id": "bia", "nome": "Bia", "cargo": "Talent Acquisition", "nervoso": -5,
		"aparencia": {"sexo": "f", "corpo": "magro", "altura": "medio", "pele": "f2d0b0", "cabelo": "cacheado", "cor_cabelo": "c0652a", "oculos": false, "barba": false, "peca": "camisa", "cor_roupa": "f2c14e", "cor_calca": "8a7a5a"},
		"saudacao": "Oiê, %s! Pega um cafezinho aí, relaxa, aqui é um bate-papo, tá?",
		"aprovado": "Amei demais! Vou levar seu nome lá pra dentro com carinho!",
		"reprovado": "Foi um prazer! Vou guardar seu perfil com muito carinho no banco de talentos."},
	{"id": "rogerio", "nome": "Rogério", "cargo": "Gerente de Engenharia", "nervoso": 10,
		"aparencia": {"sexo": "m", "corpo": "gordo", "altura": "medio", "pele": "e9a070", "cabelo": "raspado", "cor_cabelo": "a8a8bc", "oculos": true, "barba": true, "peca": "camisa", "cor_roupa": "3d3d4d", "cor_calca": "2a2a35"},
		"saudacao": "Boa tarde, %s. Rogério. Tenho outra reunião em 30 minutos. Pode começar.",
		"aprovado": "Hm. Razoável. Vou recomendar. Não se acostume.",
		"reprovado": "Certo. Obrigado. Próximo."},
	{"id": "carol", "nome": "Carol", "cargo": "RH", "nervoso": 0,
		"aparencia": {"sexo": "f", "corpo": "medio", "altura": "alto", "pele": "5a3a24", "cabelo": "cacheado", "cor_cabelo": "1a1423", "oculos": true, "barba": false, "peca": "moletom", "cor_roupa": "8e5bd6", "cor_calca": "34508a"},
		"saudacao": "Olá, %s! Sou a Carol. Antes de começar: qual seu signo? Brincadeira. (Ou não.)",
		"aprovado": "Mandou muito bem! Fica de olho nas mensagens.",
		"reprovado": "Obrigada pela conversa! A gente segue em contato. (Não segue.)"},
	{"id": "caio", "nome": "Caio", "cargo": "CTO e cofundador", "nervoso": -5,
		"aparencia": {"sexo": "m", "corpo": "magro", "altura": "medio", "pele": "f2d0b0", "cabelo": "baguncado", "cor_cabelo": "e8c060", "oculos": false, "barba": false, "peca": "moletom", "cor_roupa": "e0475a", "cor_calca": "2a2a35"},
		"saudacao": "Fala, %s, meu fera! Aqui a gente é tipo uma família. Uma família que bate meta.",
		"aprovado": "Brabo demais! Bora disruptar juntos. O RH (que sou eu também) te chama.",
		"reprovado": "Valeu, fera! Agora não é o fit, mas o universo é abundante."},
]


static func recrutador(id: String) -> Dictionary:
	for r in RECRUTADORES:
		if r["id"] == id:
			return r
	return RECRUTADORES[0]


## Assinatura nas mensagens: "Davi · Tech Lead · TechNorte".
static func assinatura(r: Dictionary, empresa: String) -> String:
	return "%s · %s · %s" % [r["nome"], r["cargo"], empresa]


# ---------- Quem manda ----------
## O efeito de estresse é aplicado na chegada; a personalidade fica para o dia de trabalho.
const CHEFES := [
	{"id": "nara", "nome": "Nara", "cargo": "Tech Lead", "estresse": -3,
		"aparencia": {"sexo": "f", "corpo": "medio", "altura": "baixo", "pele": "c08552", "cabelo": "cacheado", "cor_cabelo": "1a1423", "oculos": true, "barba": false, "peca": "moletom", "cor_roupa": "2a9d8f", "cor_calca": "34508a"},
		"saudacao": "Primeiro lê o README. Se ele existir, já é uma vitória."},
	{"id": "beto", "nome": "Beto", "cargo": "Gerente de Projetos", "estresse": 5,
		"aparencia": {"sexo": "m", "corpo": "gordo", "altura": "medio", "pele": "f2b48a", "cabelo": "raspado", "cor_cabelo": "3b2418", "oculos": false, "barba": true, "peca": "camisa", "cor_roupa": "e0475a", "cor_calca": "2a2a35"},
		"saudacao": "Bem-vindo! Já marquei uma reunião para explicar nossas reuniões."},
	{"id": "iris", "nome": "Íris", "cargo": "Head de Engenharia", "estresse": 2,
		"aparencia": {"sexo": "f", "corpo": "magro", "altura": "alto", "pele": "5a3a24", "cabelo": "longo", "cor_cabelo": "1a1423", "oculos": false, "barba": false, "peca": "camisa", "cor_roupa": "8e5bd6", "cor_calca": "34508a"},
		"saudacao": "Bora alinhar expectativas. A minha é entregar ontem."},
	{"id": "tito", "nome": "Tito", "cargo": "Coordenador", "estresse": -1,
		"aparencia": {"sexo": "m", "corpo": "medio", "altura": "alto", "pele": "e9a070", "cabelo": "baguncado", "cor_cabelo": "a8a8bc", "oculos": true, "barba": true, "peca": "moletom", "cor_roupa": "3f8fd6", "cor_calca": "8a7a5a"},
		"saudacao": "Se der erro, reinicia. Se funcionar, não conta pro comercial."},
]


static func chefe(id: String) -> Dictionary:
	for pessoa in CHEFES:
		if pessoa["id"] == id:
			return pessoa
	return CHEFES[0]
