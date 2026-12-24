extends Control
## Expediente V2, lote 3 (ADR 0025): reuniões do expediente como videochamada, no estilo da
## Entrevista V2 (molduras, cenários, legenda e respostas). Cobre onboarding, daily,
## conversa sobre a ausência e a "call rapidinha" do colega. Só lê o estado e emite ações;
## as regras e consequências continuam em Trabalho e AgendaTrabalho.
signal agir(acao: String, valor: int)

const FASES := ["onboarding", "daily", "justificativa", "interrupcao"]
const TAMANHO := Vector2(820, 286)
## Retângulos locais (820×286).
const R_CABECALHO := Rect2(0, 0, 820, 24)
const R_PRINCIPAL := Rect2(0, 30, 300, 168)
const R_VOCE := Rect2(0, 204, 146, 82)
const R_TERCEIRO := Rect2(154, 204, 146, 82)
const R_FALA := Rect2(308, 30, 512, 70)
const R_RESPOSTAS := Rect2(308, 106, 512, 180)

var _quadros: Array[Dictionary] = []
var _fase := ""

var _cabecalho_rotulo: Label
var _titulo := ""

func _ready() -> void:
	clip_contents = true
	TemaEntrevistaV2.aplicar(self)
	# Autoload pelo caminho: o teste de núcleo carrega este script sem a árvore do jogo.
	var jogo := get_node_or_null("/root/Game")
	if jogo != null:
		jogo.tempo_mudou.connect(_tick)

## O cabeçalho acompanha o relógio da partida (a reunião pode estar com o relógio andando).
func _tick(s: GameState) -> void:
	if is_instance_valid(_cabecalho_rotulo) and s != null:
		_cabecalho_rotulo.text = "● AO VIVO · %s · %s · %s" % [_titulo, str(s.emprego.get("empresa", "Empresa")), GameClock.formatar_hora(s.minuto)]

static func trata(fase: String) -> bool:
	return fase in FASES

func _jogo() -> Node:
	return get_node_or_null("/root/Game")


func atualizar() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_quadros.clear()
	var jogo := _jogo()
	var s: GameState = jogo.state if jogo != null else null
	if s == null:
		return
	var j: Dictionary = s.trabalho.get("jornada", {})
	_fase = str(j.get("fase", ""))
	if not trata(_fase):
		return
	var fundo := ColorRect.new()
	fundo.name = "Tela"
	fundo.color = Paleta.FUNDO_TERMINAL
	fundo.size = TAMANHO
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	var colega := Trabalho.colega(s)
	var empresa := str(s.emprego.get("empresa", "Empresa"))
	var c := conteudo(s)
	_titulo = str(c["titulo"])
	_cabecalho("● AO VIVO · %s · %s · %s" % [c["titulo"], empresa, GameClock.formatar_hora(s.minuto)])
	var cenario_voce := "escritorio" if j.get("local", "casa") == "escritorio" else "quitinete"
	if _fase == "interrupcao":
		_quadro("Principal", "escritorio", _aparencia(colega), "%s · Dev" % colega["nome"], R_PRINCIPAL, "")
		_quadro("Terceiro", "escritorio", _aparencia(chefe), "%s · câmera off" % chefe["nome"], R_TERCEIRO, Expressoes.do_cargo(str(chefe["cargo"])), true)
	else:
		_quadro("Principal", "escritorio", _aparencia(chefe), "%s · %s" % [chefe["nome"], chefe["cargo"]], R_PRINCIPAL, Expressoes.do_cargo(str(chefe["cargo"])))
		if _fase == "daily":
			_quadro("Terceiro", "escritorio", _aparencia(colega), colega["nome"], R_TERCEIRO, "")
		else:
			_pauta(s)
	_quadro("Voce", cenario_voce, s.personagem, "Você", R_VOCE, Expressoes.do_jogador(s))
	var fala := _caixa("Fala", "CaixaV2", R_FALA)
	var texto := _rotulo("TextoV2")
	texto.name = "Texto"
	texto.text = str(c["fala"])
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fala.add_child(texto)
	var rolagem := ScrollContainer.new()
	rolagem.name = "Respostas"
	rolagem.position = R_RESPOSTAS.position
	rolagem.size = R_RESPOSTAS.size
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.follow_focus = true
	add_child(rolagem)
	var lista := VBoxContainer.new()
	lista.name = "Lista"
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(lista)
	var primeiro: Button = null
	for i in c["respostas"].size():
		var b := Button.new()
		b.name = "Resposta%d" % i
		b.theme_type_variation = "RespostaV2"
		b.text = str(c["respostas"][i])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 42)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var acao := str(c["acao"])
		var valor: int = i
		b.pressed.connect(func(): agir.emit(acao, valor))
		lista.add_child(b)
		if primeiro == null:
			primeiro = b
	if primeiro and is_visible_in_tree():
		primeiro.grab_focus.call_deferred()
	(_quadros[0]["figura"] as FiguraPersonagem).comecar_fala(1.2)

## Texto de cada reunião. As respostas seguem a ordem dos valores das ações em Trabalho.
static func conteudo(s: GameState) -> Dictionary:
	var fase := str(s.trabalho.get("jornada", {}).get("fase", ""))
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	var colega := Trabalho.colega(s)
	match fase:
		"onboarding":
			return {"titulo": "Onboarding · 30 min", "acao": "onboarding",
				"fala": "%s: %s Manual do time: reproduzir, corrigir, testar, abrir PR, revisar. Qual evidência libera um PR?" % [chefe["nome"], chefe["saudacao"]],
				"respostas": ["Teste do caso corrigido e dos casos afetados", "Um 'confia' do autor", "Não prestar atenção · pular em 5 min"]}
		"daily":
			return {"titulo": "Daily · 15 min", "acao": "daily",
				"fala": "%s: Bom dia, time. Rodada rápida: o que fez, o que vai fazer e o que te trava?\n%s: %s" % [chefe["nome"], colega["nome"], colega["fala"]],
				"respostas": ["Informar progresso e plano do dia", "Pedir ajuda com os impedimentos", "Dizer que está quase pronto sem olhar o ticket"]}
		"justificativa":
			return {"titulo": "Conversa com %s" % chefe["nome"], "acao": "justificar",
				"fala": "%s: %s" % [chefe["nome"], motivo_da_conversa(s)],
				"respostas": ["Assumir o atraso e combinar um plano", "Explicar que o motorista cancelou a corrida", "Culpar o colega: ele não me chamou"]}
		"interrupcao":
			return {"titulo": "Call rapidinha", "acao": "interrupcao",
				"fala": "%s: Uma call rapidinha? Coisa de cinco minutinhos, juro." % colega["nome"],
				"respostas": ["Ajudar agora · 30 min", "Combinar outro horário · 5 min", "Fingir que caiu a conexão"]}
	return {"titulo": "", "acao": "", "fala": "", "respostas": []}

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
	var r: Array[Button] = []
	for b in find_children("Resposta*", "Button", true, false):
		r.append(b)
	return r

func _aparencia(pessoa: Dictionary) -> Dictionary:
	return Aparencia.normalizar(pessoa.get("aparencia", {}))

func _cabecalho(texto: String) -> void:
	var l := _rotulo("DestaqueV2")
	l.name = "Cabecalho"
	l.text = texto
	l.position = R_CABECALHO.position + Vector2(4, 0)
	l.size = R_CABECALHO.size - Vector2(8, 0)
	l.clip_text = true
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(l)
	_cabecalho_rotulo = l
	var linha := ColorRect.new()
	linha.color = Color(Paleta.LILAS, 0.5)
	linha.position = Vector2(0, R_CABECALHO.end.y + 2)
	linha.size = Vector2(TAMANHO.x, 1)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(linha)

func _pauta(s: GameState) -> void:
	var p := _caixa("Pauta", "PainelV2", R_TERCEIRO)
	var l := _rotulo("RotuloV2")
	var a: Dictionary = s.trabalho.get("jornada", {}).get("agenda_daily", {})
	var daily := "Daily de hoje: %s" % GameClock.formatar_hora(int(a["hora"])) if a.has("hora") and str(a.get("status", "")) in ["agendada", "adiada", "convocada"] else ""
	l.text = "Confiança %d/100\n%s\n%s" % [int(s.trabalho.get("confianca", 60)), "Pauta: alinhamento" if _fase == "onboarding" else "Pauta: ausência", daily]
	p.add_child(l)

func _quadro(nome: String, cenario: String, aparencia: Dictionary, rotulo: String, r: Rect2, expressao: String, desligada := false) -> void:
	var raiz := Control.new()
	raiz.name = nome
	raiz.clip_contents = true
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.position = r.position
	raiz.size = r.size
	add_child(raiz)
	var fundo := TextureRect.new()
	fundo.name = "Cenario"
	fundo.texture = TemaEntrevistaV2.cenario(cenario, r.size)
	fundo.size = r.size
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(fundo)
	var k := maxi(1, int(r.size.y / 80.0))
	var busto := Control.new()
	busto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busto.scale = Vector2(k, k)
	raiz.add_child(busto)
	var figura := FiguraPersonagem.new()
	figura.name = "Figura"
	figura.definir(aparencia)
	if not expressao.is_empty():
		figura.definir_base(expressao)
	figura.position = figura.posicao_do_rosto(r.size / float(k)).floor()
	busto.add_child(figura)
	if desligada:
		var off := ColorRect.new()
		off.color = Paleta.FUNDO_TERMINAL
		off.size = r.size
		off.mouse_filter = Control.MOUSE_FILTER_IGNORE
		raiz.add_child(off)
	var etiqueta := PanelContainer.new()
	etiqueta.name = "Etiqueta"
	etiqueta.theme_type_variation = "EtiquetaV2"
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(etiqueta)
	var texto := _rotulo("RotuloV2")
	texto.text = rotulo
	texto.autowrap_mode = TextServer.AUTOWRAP_OFF # com quebra, o nome virava uma letra por linha
	texto.add_theme_color_override("font_color", Paleta.PAPEL)
	etiqueta.add_child(texto)
	etiqueta.reset_size()
	etiqueta.position = Vector2(4, r.size.y - etiqueta.size.y - 4).floor()
	var moldura := Panel.new()
	moldura.add_theme_stylebox_override("panel", TemaEntrevistaV2.nine("videomoldura", [0, 0, 0, 0]))
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.size = r.size
	raiz.add_child(moldura)
	_quadros.append({"raiz": raiz, "figura": figura})

func _caixa(nome: String, variacao: String, r: Rect2) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = nome
	p.theme_type_variation = variacao
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	return p

func _rotulo(variacao: String) -> Label:
	var l := Label.new()
	l.theme_type_variation = variacao
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
