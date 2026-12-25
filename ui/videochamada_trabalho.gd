extends Control
## Expediente V2 (ADR 0025): adaptador das reuniões do expediente para a Videochamada V3.
## Cobre onboarding, daily, conversa sobre ausência/atraso (1:1 com o gestor) e a "call
## rapidinha" do colega. Lê o estado, monta participantes e Paper Doll, e emite as mesmas
## ações de antes (agir → Game.acao_trabalho → Trabalho). Regras, penalidades, relógio e
## transições continuam em Trabalho, AgendaTrabalho e Game.
signal agir(acao: String, valor: int)

const FASES := ["onboarding", "daily", "justificativa", "interrupcao"]
const CENA_V3 := "res://ui/videochamada_v3/videochamada_v3.tscn"
## Mesma rotina de enquadramento da Entrevista V2 (escala inteira do busto).
const ENTREVISTA := "res://scenes/entrevista/entrevista.gd"
const TAMANHO := Vector2(844, 390)

var _v3: VideochamadaV3
var _figuras: Dictionary = {} # id do quadro -> FiguraPersonagem
var _conteudo: Dictionary = {}
var _fase := ""
var _chave := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_v3 = load(CENA_V3).instantiate()
	_v3.name = "VideochamadaV3"
	_v3.fonte_ui = load(UiTheme.CAMINHO_FONTE_TEXTO) # antes de entrar na árvore
	add_child(_v3)
	_v3.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_v3.resposta_escolhida.connect(_ao_escolher)
	_v3.microfone_alterado.connect(func(ligado: bool): _v3.definir_microfone("voce", ligado))
	_v3.camera_alterada.connect(func(ligada: bool): _v3.definir_camera("voce", ligada))
	_v3.encerrar_solicitado.connect(_pedir_encerrar)
	_v3.encerramento_confirmado.connect(_encerrar_confirmado)
	# Autoload pelo caminho: o teste de núcleo carrega este script sem a árvore do jogo.
	var jogo := get_node_or_null("/root/Game")
	if jogo != null:
		jogo.tempo_mudou.connect(_tick)


static func trata(fase: String) -> bool:
	return fase in FASES


func _jogo() -> Node:
	return get_node_or_null("/root/Game")


func chamada() -> VideochamadaV3:
	return _v3


## O cabeçalho acompanha o relógio da partida (parado durante a reunião).
func _tick(s: GameState) -> void:
	if s != null and is_visible_in_tree() and not _conteudo.is_empty():
		_v3.definir_horario(GameClock.formatar_hora(s.minuto), int(_conteudo["minutos"]))


## Monta a reunião da fase atual. Só reconstrói quando a reunião muda: o foco, a rolagem e
## a fala em curso sobrevivem a eventos que não mudam a conversa.
func atualizar() -> void:
	var jogo := _jogo()
	var s: GameState = jogo.state if jogo != null else null
	if s == null:
		return
	var j: Dictionary = s.trabalho.get("jornada", {})
	_fase = str(j.get("fase", ""))
	if not trata(_fase):
		_chave = ""
		return
	var participantes := participantes_da_fase(s)
	var c := conteudo(s)
	var chave := str([_fase, s.dia, c, participantes, s.personagem])
	if chave == _chave:
		return
	_chave = chave
	_conteudo = c
	_v3.configurar(str(c["tipo"]), str(s.emprego.get("empresa", "Empresa")), GameClock.formatar_hora(s.minuto), int(c["minutos"]), participantes)
	_figuras.clear()
	for p in participantes:
		_montar_figura(str(p["id"]), p["aparencia"], str(p.get("expressao", "")))
	_v3.definir_microfone("voce", _v3.microfone_ligado())
	_v3.definir_camera("voce", _v3.camera_ligada())
	var opcoes: Array = []
	for i in c["respostas"].size():
		opcoes.append({"id": str(i), "texto": str(c["respostas"][i])})
	_v3.mostrar_turno(str(c["falante"]), str(c["texto"]), opcoes, str(c["aparte"]))
	if int(c["saida"]) < 0:
		_v3.definir_encerrar(false, motivo_reuniao_obrigatoria(str(c["tipo"])))
	else:
		_v3.definir_encerrar(true)
	var quem := str(c["quem_fala"])
	_v3.destacar(quem)
	if _figuras.has(quem):
		(_figuras[quem] as FiguraPersonagem).comecar_fala(1.2)
	if is_visible_in_tree():
		_v3.focar_primeira.call_deferred()


## Quadros da reunião, na ordem da Videochamada V3: principal, você, terceiro opcional.
static func participantes_da_fase(s: GameState) -> Array:
	var j: Dictionary = s.trabalho.get("jornada", {})
	var fase := str(j.get("fase", ""))
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	var colega := Trabalho.colega(s)
	var cenario_voce := "escritorio" if j.get("local", "casa") == "escritorio" else "quitinete"
	var voce := {"id": "voce", "nome": "Você", "cenario": cenario_voce,
		"aparencia": Aparencia.normalizar(s.personagem), "expressao": Expressoes.do_jogador(s)}
	var gestor := {"id": "principal", "nome": str(chefe["nome"]), "cargo": str(chefe["cargo"]), "cenario": "escritorio",
		"aparencia": Aparencia.normalizar(chefe.get("aparencia", {})), "expressao": Expressoes.do_cargo(str(chefe["cargo"]))}
	var dev := {"nome": str(colega["nome"]), "cargo": "Dev", "cenario": "escritorio",
		"aparencia": Aparencia.normalizar(colega.get("aparencia", {})), "expressao": ""}
	match fase:
		"interrupcao":
			var p := dev.duplicate()
			p["id"] = "principal"
			var t := gestor.duplicate()
			t["id"] = "terceiro"
			t["camera"] = false # o gestor só escuta, com a câmera desligada
			return [p, voce, t]
		"daily":
			var t := dev.duplicate()
			t["id"] = "terceiro"
			return [gestor, voce, t]
	return [gestor, voce]


## Texto de cada reunião. As respostas seguem a ordem dos valores das ações em Trabalho.
## saida: índice da resposta que já significa sair da chamada (−1 se não existe saída).
static func conteudo(s: GameState) -> Dictionary:
	var fase := str(s.trabalho.get("jornada", {}).get("fase", ""))
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	var colega := Trabalho.colega(s)
	match fase:
		"onboarding":
			var texto := "%s Manual do time: reproduzir, corrigir, testar, abrir PR, revisar. Qual evidência libera um PR?" % chefe["saudacao"]
			return _pacote("Onboarding", "Onboarding · 30 min", 30, "onboarding", str(chefe["nome"]), "principal", texto, "",
				["Teste do caso corrigido e dos casos afetados", "Um 'confia' do autor", "Não prestar atenção · pular em 5 min"], 2)
		"daily":
			return _pacote("Daily", "Daily · 15 min", Trabalho.DURACAO_DAILY, "daily", str(chefe["nome"]), "principal",
				"Bom dia, time. Rodada rápida: o que fez, o que vai fazer e o que te trava?", "%s: %s" % [colega["nome"], colega["fala"]],
				["Informar progresso e plano do dia", "Pedir ajuda com os impedimentos", "Dizer que está quase pronto sem olhar o ticket"], -1)
		"justificativa":
			return _pacote("Conversa", "Conversa com %s" % chefe["nome"], 5, "justificar", str(chefe["nome"]), "principal",
				motivo_da_conversa(s), "",
				["Assumir o atraso e combinar um plano", "Explicar que o motorista cancelou a corrida", "Culpar o colega: ele não me chamou"], -1)
		"interrupcao":
			return _pacote("Call rapidinha", "Call rapidinha", 5, "interrupcao", str(colega["nome"]), "principal",
				"Uma call rapidinha? Coisa de cinco minutinhos, juro.", "",
				["Ajudar agora · 30 min", "Combinar outro horário · 5 min", "Fingir que caiu a conexão"], 2)
	return {"titulo": "", "tipo": "", "minutos": 0, "acao": "", "falante": "", "quem_fala": "", "texto": "", "aparte": "", "fala": "", "respostas": [], "saida": -1}


static func _pacote(tipo: String, titulo: String, minutos: int, acao: String, falante: String, quem: String, texto: String, aparte: String, respostas: Array, saida: int) -> Dictionary:
	var fala := "%s: %s" % [falante, texto]
	if not aparte.is_empty():
		fala += "\n" + aparte
	return {"titulo": titulo, "tipo": tipo, "minutos": minutos, "acao": acao, "falante": falante, "quem_fala": quem,
		"texto": texto, "aparte": aparte, "fala": fala, "respostas": respostas, "saida": saida}


## A conversa existe por três motivos (Trabalho._entrar e AgendaTrabalho): atraso na entrada
## de hoje, daily perdida hoje ou daily perdida num dia anterior. A fala diz qual foi.
static func motivo_da_conversa(s: GameState) -> String:
	var t := s.trabalho
	var j: Dictionary = t.get("jornada", {})
	var atraso := int(j.get("atraso", 0))
	var partes: Array[String] = []
	if t.get("daily_pendente", false):
		var dia := int(t.get("daily_falta_dia", s.dia))
		if dia < s.dia:
			partes.append("No dia %s você não apareceu na daily." % GameClock.formatar_data_compacta(dia))
		else:
			partes.append("Você não apareceu na daily de hoje.")
	if atraso > 0:
		partes.append("Hoje você entrou %d min depois do horário." % atraso)
	if partes.is_empty():
		partes.append("Precisamos alinhar uma ausência.")
	return " ".join(partes) + " O que aconteceu?"


func respostas() -> Array[Button]:
	return _v3.respostas() if _v3 != null else ([] as Array[Button])


## Escala inteira do quadro. O principal aproxima rosto, ombros e busto (2×).
## As câmeras secundárias mantêm a escala da Entrevista V2.
static func escala_do_quadro(id: String, altura: float) -> int:
	if id == "principal":
		return 2
	# Mesma regra inteira da Entrevista V2, sem carregar a cena (o teste de núcleo não tem Game).
	return maxi(1, int(altura / 80.0))


static func motivo_reuniao_obrigatoria(tipo: String) -> String:
	return "A %s é obrigatória e só termina com uma resposta." % tipo.to_lower()


## Figura real (FiguraPersonagem + Paper Doll) no slot: escala inteira uniforme e âncora
## dos olhos. O principal usa 2×; o slot recorta, a interface não é cortada.
func _montar_figura(id: String, aparencia: Dictionary, expressao: String) -> void:
	var slot := _v3.slot_camera(id)
	if slot == null:
		return
	var area := _v3.area_retrato(id)
	var k: int = escala_do_quadro(id, slot.size.y)
	var busto := Control.new()
	busto.name = "Busto"
	busto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busto.scale = Vector2(k, k)
	slot.add_child(busto)
	var figura := FiguraPersonagem.new()
	figura.name = "Figura"
	figura.definir(aparencia)
	if not expressao.is_empty():
		figura.definir_base(expressao)
	figura.position = figura.posicao_do_rosto(area / float(k)).floor()
	# No principal em 2×, sobe 2 px lógicos para os ombros ficarem acima da legenda.
	if id == "principal":
		figura.position.y -= 2.0
	busto.add_child(figura)
	_figuras[id] = figura


func figura(id: String) -> FiguraPersonagem:
	var f = _figuras.get(id, null)
	return f as FiguraPersonagem if is_instance_valid(f) else null


func _ao_escolher(id: String) -> void:
	if _conteudo.is_empty() or not id.is_valid_int():
		return
	var fase := _fase
	agir.emit(str(_conteudo["acao"]), int(id))
	# A ação é síncrona. Se o controlador recusou (ex.: pausa manual), a mesma reunião volta a
	# aceitar uma escolha; se aceitou, a fase mudou e a tela some.
	var jogo := _jogo()
	if jogo != null and jogo.state != null and str(jogo.state.trabalho.get("jornada", {}).get("fase", "")) == fase:
		_v3.liberar_respostas()


## Encerrar usa a regra que já existe: onboarding e call do colega têm uma resposta que é sair
## (pular / fingir que caiu) e pedem confirmação. Daily e conversa são obrigatórias: o botão
## fica desligado e o motivo aparece no rodapé.
func _pedir_encerrar() -> void:
	if _conteudo.is_empty() or _v3.bloqueado():
		return
	var saida := int(_conteudo["saida"])
	if saida >= 0:
		_v3.pedir_confirmacao("Sair da chamada agora conta como \"%s\"." % str(_conteudo["respostas"][saida]), "Sair da chamada", "Continuar na chamada")
	else:
		_v3.definir_encerrar(false, motivo_reuniao_obrigatoria(str(_conteudo["tipo"])))


func _encerrar_confirmado() -> void:
	var saida := int(_conteudo.get("saida", -1))
	if saida < 0:
		return
	var b: Array[Button] = _v3.respostas()
	if saida < b.size():
		b[saida].pressed.emit() # mesmo caminho da alternativa: bloqueio de clique duplo incluído
