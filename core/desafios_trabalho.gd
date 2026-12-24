class_name DesafiosTrabalho
extends RefCounted
## Alternativas: correta, parcial (bug), errada, errada. A ordem é embaralhada.
const MAX_HABILIDADE := 5
const CATALOGO := {
	"front": [
		["O botão que converte boletos", "O cliente pediu botão azul com texto legível. Escolha a combinação na prévia.", "cor", ["Azul + texto branco", "Azul + texto azul-claro", "Vermelho de incidente", "Invisível: design minimalista"], "Contraste também é requisito. O usuário não tem visão de QA."],
		["Login sem caça ao tesouro", "Monte o login: título, e-mail, senha protegida e ação Entrar.", "login", ["Campos rotulados + senha oculta + Entrar", "Campos só com placeholder", "Senha pública + botão de curtir", "Banner ocupa toda a tela"], "Rótulos persistentes e senha protegida. O login não é uma gincana."],
		["Dashboard da felicidade obrigatória", "Organize o painel: filtros, indicadores e gráfico com legenda.", "dashboard", ["Filtros → indicadores → gráfico rotulado", "Gráfico sem legenda nem unidade", "Todos os números em um banner", "Só o logo do CEO"], "Sem contexto, o gráfico só mede a autoestima da diretoria."]
	],
	"mobile": [
		["Dedão não é stylus", "Crie uma ação azul, legível e com área de toque confortável.", "cor", ["Azul + texto branco + alvo 48", "Azul legível + alvo minúsculo", "Texto azul no azul", "Botão fora da tela"], "Área de toque também faz parte da interface."],
		["Login com teclado invasor", "Monte um login que continue utilizável com o teclado aberto.", "login", ["Campos rotulados + rolagem + área segura", "Layout fixo: teclado cobre Entrar", "Senha aparece no título", "Desabilitar teclado resolve"], "O teclado não pode sequestrar o botão Entrar."],
		["Dashboard de bolso", "Organize o painel para uma tela estreita.", "dashboard", ["Cards em coluna + filtro + legenda", "Cards sem rolagem", "Tabela com 80 colunas", "Pedir ao usuário um tablet"], "Responsivo é adaptar, não encolher a fonte até virar poeira."]
	],
	"back": [
		["Pagamento em dobro, alegria em dobro?", "Selecione o comando para uma cobrança que pode ser repetida pela rede.", "codigo", ["charge(key): transação + chave única persistida", "if not cache[key]: charge()", "while true: charge()", "log(card.number, card.cvv)"], "Idempotência persistente impede cobranças duplicadas até após reiniciar."],
		["O ID é público, os dados não", "A API recebe /pedidos/42. Como proteger o acesso?", "codigo", ["authorize(user, pedido.owner); return pedido", "if logged_in: return pedido", "return database.dump()", "allow_all(); # somos família"], "Autenticação não substitui autorização por recurso."],
		["SQL temperado pelo usuário", "Escolha como consultar o e-mail enviado no formulário.", "codigo", ["query('email = ?', [email])", "query(concat(escape_parcial(email)))", "query('SELECT ' + entrada_livre)", "DROP TABLE clientes; # limpa cache"], "Parâmetros separam dados de comandos. Fé não sanitiza SQL."]
	],
	"devops": [
		["Sextou em produção", "Monte uma pipeline com testes e recuperação antes de liberar o deploy.", "pipeline", ["Build → testes → staging → deploy + rollback", "Build → deploy sem rollback", "Deploy → testes → torcer", "Desligar alertas → deploy"], "Rollback não é pessimismo. É um plano para a sexta continuar sexta."],
		["Nuvem com cartão sem limite", "Monte o fluxo de cloud para carga variável e custo controlado.", "pipeline", ["Métricas → limites → autoscaling → alerta", "Autoscaling sem limite de custo", "Máquina gigante → desligar métricas", "Banco público → senha no README"], "Escalar sem limite também escala o boleto."],
		["Segredo que todo mundo sabe", "Monte o fluxo de credenciais do deploy.", "pipeline", ["Cofre → identidade curta → privilégio mínimo", "Cofre → token eterno compartilhado", "Senha no Git → deploy", "Dar admin para a internet"], "Segredo versionado é fofoca com histórico."]
	],
	"dados": [
		["Agente com delírio de gerente", "O agente lê documentos externos e pode executar ferramentas. Escolha a proteção.", "agente", ["Tratar texto como dado; validar ferramentas e permissões", "Filtrar só a frase ignore instruções", "Executar tudo que o documento pedir", "Dar acesso admin e chamar de autonomia"], "Conteúdo externo não ganha autoridade por estar num PDF bonito."],
		["Acurácia de apresentação", "Como avaliar o modelo antes de prometer 100% no comercial?", "agente", ["Separar teste sem vazamento + métricas por grupo", "Avaliar no mesmo conjunto do treino", "Inventar métricas otimistas", "Medir número de slides"], "Decorar a prova não é generalizar. Nem para a IA."],
		["Agente estagiário com cartão", "Seu agente pode chamar uma API paga. Escolha o fluxo.", "agente", ["Validar entrada → limitar gasto → ferramenta → auditar", "Validar entrada sem limite de gasto", "Repetir chamada até o cartão chorar", "Enviar todas as credenciais no prompt"], "Limites e auditoria: o agente não paga a fatura."]
	]
}

static func stack(s: GameState) -> String:
	return area_do_emprego(s.emprego, s.candidaturas)

static func area_do_emprego(emprego: Dictionary, candidaturas: Array) -> String:
	var valor := str(emprego.get("stack", ""))
	if CATALOGO.has(valor):
		return valor
	var c: Dictionary = {}
	for candidatura in candidaturas:
		if str(candidatura.get("id", "")) == str(emprego.get("candidatura", "")):
			c = candidatura
			break
	valor = str(c.get("stack", ""))
	if CATALOGO.has(valor):
		return valor
	var cargo := str(emprego.get("cargo", "")).to_lower()
	for chave in ["mobile", "devops", "front", "dados"]:
		if cargo.contains(chave):
			return chave
	if cargo.contains(" ia") or cargo.contains(" bi") or cargo.contains("machine"):
		return "dados"
	return "back"

static func titulo(s: GameState, id: int) -> String:
	return str(CATALOGO[stack(s)][posmod(id, 3)][0])

static func criar(s: GameState, id: int, revisao: bool = false) -> Dictionary:
	var area := stack(s)
	var tarefa: Dictionary = s.trabalho["sprint"]["tarefas"][id]
	var variante := int(tarefa.get("variante", posmod(id + int(s.trabalho.get("sprint_numero", 1)) - 1, 3)))
	var base: Array = CATALOGO[area][variante]
	var opcoes: Array = base[3].duplicate()
	var pergunta := str(base[1])
	var tipo := str(base[2])
	if revisao:
		tipo = "revisao"
		pergunta = "Revise o ticket: prove o comportamento e procure o bug antes do merge."
		opcoes = ["Testar caso real, bordas e corrigir o bug", "Aprovar só o caminho feliz", "Aprovar sem abrir o diff", "Apagar o teste vermelho"]
	var deslocamento := posmod(s.semente + s.dia + id, 4)
	var resultado: Array[String] = []
	for i in 4:
		resultado.append(str(opcoes[(i + deslocamento) % 4]))
	var desafio := {"tarefa": id, "stack": area, "tipo": tipo, "pergunta": pergunta,
		"opcoes": resultado, "correta": posmod(-deslocamento, 4), "parcial": posmod(1 - deslocamento, 4),
		"explicacao": str(base[4]), "inicio": s.minuto, "prazo": s.minuto + 60,
		"eliminadas": [], "poderes": [], "selecao": -1}
	if tipo == "pipeline":
		desafio.merge({"passo": 0, "fluxo": [], "qualidade": 0, "variante": variante})
		preparar_pipeline(desafio)
	return desafio

## Nível dos poderes do minigame (N1 a N5). Decisão do proprietário (2026-12-24): só o
## minigame lê também a Evolução: vale o maior entre a stack legada (congelada) e o atributo
## correspondente ÷ 20. Teste técnico, Linkadão e fim de jogo continuam só com s.stacks.
## Adaptadores temporários, sem equivalência técnica e sem conversão de save:
## Mobile lê Front-end; Dados lê IA. Linkadão, teste técnico e entrevistas ainda
## não leem a Evolução; a integração fica pendente (ADR 0015 e 0025).
const ATRIBUTO_DA_STACK := {"front": "front", "back": "back", "devops": "devops", "dados": "ia", "mobile": "front"}
const ATRIBUTO_POR_NIVEL := 20

static func nivel(s: GameState, d: Dictionary) -> int:
	var area := str(d.get("stack", stack(s)))
	var legado := int(s.stacks.get(area, 0))
	var pela_evolucao := 0
	if Progressao.ativa(s) and ATRIBUTO_DA_STACK.has(area):
		pela_evolucao = Progressao.valor(s, str(ATRIBUTO_DA_STACK[area])) / ATRIBUTO_POR_NIVEL
	return clampi(maxi(legado, pela_evolucao), 0, MAX_HABILIDADE)

static func poder(s: GameState, id: int) -> bool:
	var j: Dictionary = s.trabalho.get("jornada", {})
	if j.get("fase", "") != "desafio":
		return false
	var d: Dictionary = j.get("desafio", {})
	if not d.has("poderes") or s.minuto >= int(d["prazo"]) or id not in [0, 1, 2, 3] or d["poderes"].has(id):
		return false
	var n := nivel(s, d)
	if n < [1, 2, 3, 5][id] or (id == 3 and d["stack"] != "dados"):
		return false
	d["poderes"].append(id)
	if id == 1:
		d["prazo"] = int(d["prazo"]) + 30
	elif id in [0, 2]:
		for i in d["opcoes"].size():
			if i != int(d["correta"]) and i != int(d["parcial"]) and not d["eliminadas"].has(i):
				d["eliminadas"].append(i)
				break
		if id == 2 and not d["eliminadas"].has(int(d["parcial"])):
			d["eliminadas"].append(int(d["parcial"]))
		if d["eliminadas"].has(int(d.get("selecao", -1))):
			d["selecao"] = -1
	return true

## Expediente V2, lote 3 (ADR 0025): a regra antiga de +1 stack a cada 3 entregas foi
## descontinuada. s.stacks não cresce mais pelo trabalho; o XP é a única recompensa nova.
## s.trabalho.experiencia fica no save como histórico, sem uso.

## Cada escolha monta um nó real do fluxo; a qualidade acumulada decide o deploy.
static func preparar_pipeline(d: Dictionary) -> void:
	var fluxos := [
		[
			["Build reproduzível", "Build com dependências soltas", "Pular build", "Compilar no computador do CEO"],
			["Testes + staging", "Testar só se o site abre", "Apagar testes", "Aprovar pelo horóscopo"],
			["Deploy monitorado + rollback", "Deploy sem rollback", "Desligar alertas", "Deletar produção"]
		],
		[
			["Coletar métricas de carga", "Olhar só CPU", "Ignorar métricas", "Medir likes do CTO"],
			["Definir limites e orçamento", "Limitar só memória", "Escala infinita", "Cartão do estagiário"],
			["Autoscaling + alerta de custo", "Autoscaling sem alertas", "Servidor público sem firewall", "Desligar tudo às 18h"]
		],
		[
			["Buscar segredo no cofre", "Ler arquivo local compartilhado", "Senha no Git", "Senha no grupo geral"],
			["Credencial de curta duração", "Token eterno", "Token no log", "Sem autenticação"],
			["Privilégio mínimo + auditoria", "Permissões amplas", "Admin para todos", "Auditoria deletada"]
		]
	]
	var passo := int(d.get("passo", 0))
	var base: Array = fluxos[int(d.get("variante", 0))][passo]
	var correta := int(d["correta"])
	for i in 4:
		d["opcoes"][i] = base[posmod(i - correta, 4)]
	d["pergunta"] = "PIPELINE · etapa %d/3 · %s" % [passo + 1, ["Escolha a origem do fluxo.", "Adicione a proteção.", "Defina a liberação."][passo]]
	d["selecao"] = -1
