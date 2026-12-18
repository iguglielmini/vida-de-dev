extends Control
## Desktop do expediente: quadro, chat, editor e simulação visual.
signal agir(acao: String, valor: int)
var _conteudo: Control
var _relogio: Label
var _tempo: Label
var _toast: PanelContainer
var _chat := false
var _ultimo_aviso := ""
var _fase := ""
var _animacao := 0.0
var _preview: Control
var _executando := false
var _progresso_execucao := 0.0

func _ready() -> void:
	clip_contents = true
	_conteudo = Control.new()
	add_child(_conteudo)
	Game.evento.connect(_evento)
	Game.tempo_mudou.connect(_tick)
	atualizar()

func _process(delta: float) -> void:
	if Settings.reduzir_movimento or not visible or not Game.rodando:
		return
	_animacao += delta
	if is_instance_valid(_preview):
		_preview.queue_redraw()

func _evento(nome: String) -> void:
	if nome in ["trabalho_atualizado", "dia_novo"] and visible:
		atualizar.call_deferred()

func _tick(s: GameState) -> void:
	if is_instance_valid(_tempo):
		var d: Dictionary = s.trabalho.get("jornada", {}).get("desafio", {})
		_tempo.text = ("%d min de jogo" % maxi(0, int(d["prazo"]) - s.minuto)) if d.has("prazo") else "Sem cronômetro"
	if visible and s.trabalho.get("jornada", {}).get("fase", "") == "desafio":
		var d: Dictionary = s.trabalho["jornada"]["desafio"]
		if d.has("prazo") and s.minuto >= int(d["prazo"]):
			agir.emit("tempo_esgotado", 0)

func _caixa(pai: Control, rect: Rect2, cor: Color) -> ColorRect:
	var c := ColorRect.new()
	c.position = rect.position
	c.size = rect.size
	c.color = cor
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(c)
	return c

func _label(pai: Control, texto: String, rect: Rect2, tamanho: int = 18, cor: Color = Paleta.PAPEL) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = rect.position
	l.size = rect.size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	l.size = rect.size
	return l

func _botao(pai: Control, texto: String, rect: Rect2, callback: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = rect.position
	b.size = rect.size
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(callback)
	pai.add_child(b)
	b.size = rect.size
	return b

func atualizar() -> void:
	if not is_inside_tree():
		return
	for c in _conteudo.get_children():
		_conteudo.remove_child(c)
		c.queue_free()
	_tempo = null
	_preview = null
	var s := Game.state
	var j: Dictionary = s.trabalho.get("jornada", {})
	_fase = str(j.get("fase", ""))
	if _fase not in ["quadro", "desafio"]:
		_chat = false
	if _fase != "quadro" and is_instance_valid(_toast):
		_toast.hide()
	_caixa(_conteudo, Rect2(0, 0, 820, 286), Paleta.FUNDO_MENU)
	_caixa(_conteudo, Rect2(0, 0, 820, 30), Paleta.AZUL_NOITE)
	_label(_conteudo, "DEV OS  /  %s" % ("Editor de gambiarra" if _fase == "desafio" else ("Tralha · sprint %d" % int(s.trabalho.get("sprint_numero", 1)) if _fase == "quadro" else "Zlack · sala do time")), Rect2(10, 3, 480, 24), 21, Paleta.AMARELO)
	_botao(_conteudo, "# Zlack", Rect2(690, 2, 122, 26), func():
		_chat = not _chat
		atualizar()).disabled = _fase not in ["quadro", "desafio"]
	if _chat:
		_chat_view()
	elif _fase == "quadro":
		_quadro()
	elif _fase == "desafio":
		_minigame()
	var aviso := str(s.trabalho.get("aviso", ""))
	if _fase == "quadro" and not aviso.is_empty() and aviso != _ultimo_aviso:
		_ultimo_aviso = aviso
		_notificar(aviso)

func _quadro() -> void:
	var s := Game.state
	var j: Dictionary = s.trabalho["jornada"]
	_label(_conteudo, AgendaTrabalho.descricao(s), Rect2(10, 32, 575, 24), 17, Paleta.AZUL_FOCO)
	if AgendaTrabalho.pode_entrar(s):
		_botao(_conteudo, "Entrar na daily", Rect2(600, 32, 212, 26), func(): agir.emit("entrar_daily", 0))
	elif j.get("agenda_daily", {}).get("status", "") in ["agendada", "adiada"]:
		_botao(_conteudo, "Aguardar chamada", Rect2(600, 32, 212, 26), func(): agir.emit("esperar_daily", 0))
	var nomes := ["A FAZER", "EM ANDAMENTO / REVISÃO", "CONCLUÍDO"]
	var cores := [Paleta.AZUL_FOCO, Paleta.AMARELO, Paleta.VERDE]
	var bloqueado := AgendaTrabalho.bloqueia_bloco(s) or s.energia < 10 or s.minuto > int(Trabalho.horario(s)["fim"]) - 90
	for col in 3:
		var x := 8 + col * 270
		_caixa(_conteudo, Rect2(x, 62, 264, 180), Paleta.AZUL_NOITE)
		_label(_conteudo, nomes[col], Rect2(x + 8, 65, 248, 22), 17, cores[col])
		var scroll := ScrollContainer.new()
		scroll.position = Vector2(x + 6, 91)
		scroll.size = Vector2(252, 145)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_conteudo.add_child(scroll)
		var lista := VBoxContainer.new()
		lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(lista)
		var quantidade := 0
		for t in s.trabalho["sprint"]["tarefas"]:
			var etapa := str(t["etapa"])
			var grupo := 0 if etapa == "a_fazer" else (2 if etapa == "concluida" else 1)
			if grupo != col:
				continue
			quantidade += 1
			var b := Button.new()
			var prefixo := "A fazer" if col == 0 else ("Revisão" if etapa == "revisao" else ("Entregue" if col == 2 else "Retomar"))
			b.text = "%s · DEV-%02d\n%s%s" % [prefixo, int(t["id"]) + 1, t["titulo"], " · BUG" if t.get("bug", false) else ""]
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.add_theme_font_size_override("font_size", 18)
			b.custom_minimum_size = Vector2(0, 62)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.disabled = col == 2 or bloqueado
			b.pressed.connect(func(): agir.emit("tarefa", int(t["id"])))
			lista.add_child(b)
		if quantidade == 0:
			var vazio := Label.new()
			vazio.text = "Nada aqui. Ainda."
			vazio.add_theme_font_size_override("font_size", 18)
			lista.add_child(vazio)
	_botao(_conteudo, "Pausa · 15 min", Rect2(8, 250, 155, 32), func(): agir.emit("pausa", 0)).disabled = int(j["pausas"]) >= 2
	_botao(_conteudo, "Almoço · 1h", Rect2(169, 250, 147, 32), func(): agir.emit("almoco", 0)).disabled = j["almoco"]
	_botao(_conteudo, "Cumprir restante", Rect2(322, 250, 178, 32), func(): agir.emit("cumprir", 0))
	_label(_conteudo, "Daily primeiro; tickets depois." if AgendaTrabalho.bloqueia_bloco(s) else "3 entregas revisadas = +1 skill.", Rect2(510, 252, 302, 30), 17, Paleta.CINZA_CLARO)

func _chat_view() -> void:
	var s := Game.state
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	_label(_conteudo, "# geral · a família que marca reunião", Rect2(16, 40, 760, 30), 23, Paleta.AZUL_FOCO)
	_label(_conteudo, "%s: Bom dia! O verde do status entrega sprint?" % chefe["nome"], Rect2(16, 80, 780, 40), 21)
	_label(_conteudo, "%s: %s" % [Trabalho.colega(s)["nome"], Trabalho.colega(s)["fala"]], Rect2(16, 126, 780, 42), 21)
	_label(_conteudo, "Agenda: " + AgendaTrabalho.descricao(s), Rect2(16, 174, 780, 40), 20, Paleta.AMARELO)
	_label(_conteudo, str(s.trabalho.get("aviso", "Nenhuma cobrança nova. Aproveite.")), Rect2(16, 222, 780, 55), 18, Paleta.VERDE)

func _minigame() -> void:
	var s := Game.state
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var margem := 10
	if CatalogoPaper.combinacao_pronta(s.personagem):
		var janela := Control.new()
		janela.position = Vector2(8, 32)
		janela.size = Vector2(56, 52)
		janela.clip_contents = true
		janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_conteudo.add_child(janela)
		var figura := FiguraPersonagem.new()
		figura.definir(s.personagem)
		figura.definir_base(Expressoes.do_jogador(s))
		figura.position = figura.posicao_do_rosto(janela.size)
		janela.add_child(figura)
		margem = 70
	_label(_conteudo, str(d["pergunta"]), Rect2(margem, 34, 640 - margem, 46), 19)
	_tempo = _label(_conteudo, "%d min de jogo" % maxi(0, int(d.get("prazo", s.minuto)) - s.minuto), Rect2(654, 35, 158, 26), 18, Paleta.AMARELO)
	_tick(s)
	_preview = Control.new()
	_preview.position = Vector2(8, 86)
	_preview.size = Vector2(244, 144)
	_preview.draw.connect(_desenhar_preview.bind(_preview))
	_conteudo.add_child(_preview)
	_label(_conteudo, "PRÉVIA · selecione e execute", Rect2(12, 232, 240, 24), 16, Paleta.AZUL_FOCO)
	for i in d["opcoes"].size():
		var b := _botao(_conteudo, str(d["opcoes"][i]), Rect2(262 + (i % 2) * 277, 86 + int(i / 2.0) * 69, 270, 63), func(): agir.emit("selecionar", i))
		b.disabled = d.get("eliminadas", []).has(i)
		if int(d.get("selecao", -1)) == i:
			b.theme_type_variation = "Primario"
	var nivel := DesafiosTrabalho.nivel(s, d)
	var nomes := ["N1 · −erro", "N2 · +tempo", "N3 · −bug", "N5 · Claudete"]
	for i in 4:
		var b := _botao(_conteudo, nomes[i], Rect2(8 + i * 126, 252, 120, 34), func(): agir.emit("poder", i))
		b.disabled = not d.has("poderes") or nivel < [1, 2, 3, 5][i] or d.get("poderes", []).has(i) or (i == 3 and d.get("stack", "") != "dados")
		b.tooltip_text = "Nível %d%s. Uso único por desafio." % [[1, 2, 3, 5][i], " em Dados e IA" if i == 3 else " na especialidade"]
	_label(_conteudo, "Skill %d/5" % nivel, Rect2(515, 260, 90, 24), 18, Paleta.VERDE)
	_botao(_conteudo, ("Adicionar etapa ▶" if d.get("tipo", "") == "pipeline" and int(d.get("passo", 0)) < 2 else "Executar ▶"), Rect2(625, 250, 187, 34), func(): _executar(d)).disabled = int(d.get("selecao", -1)) < 0

func _desenhar_preview(c: Control) -> void:
	var d: Dictionary = Game.state.trabalho.get("jornada", {}).get("desafio", {})
	if d.is_empty():
		return
	var escolhido := int(d.get("selecao", -1))
	var certo := escolhido == int(d["correta"])
	var parcial := escolhido == int(d.get("parcial", -2))
	var tipo := str(d.get("tipo", "codigo"))
	c.draw_rect(Rect2(0, 0, 244, 144), Paleta.TINTA)
	var fonte: Font = get_theme_default_font()
	var pulso := 0 if Settings.reduzir_movimento else int(_animacao * 3) % 4
	if tipo in ["cor", "login", "dashboard"]:
		var mobile: bool = d.get("stack", "") == "mobile"
		var x := 65 if mobile else 12
		var w := 114 if mobile else 220
		c.draw_rect(Rect2(x, 10, w, 123), Paleta.PAPEL)
		c.draw_rect(Rect2(x, 10, w, 18), Paleta.AZUL)
		c.draw_string(fonte, Vector2(x + 7, 24), "Login" if tipo == "login" else "Preview.app", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Paleta.PAPEL)
		if tipo == "cor":
			var cor := (Paleta.AZUL if certo or parcial else Paleta.VERMELHO) if escolhido >= 0 else Paleta.LILAS
			c.draw_rect(Rect2(x + 10, 62, (w - 60 if parcial and mobile else w - 20), (18 if parcial and mobile else 35)), cor)
			c.draw_string(fonte, Vector2(x + 20, 86), "ENTRAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Paleta.AZUL_FOCO if parcial else Paleta.PAPEL)
		elif tipo == "login":
			for i in 2:
				c.draw_rect(Rect2(x + 9, 38 + i * 27, w - 18, 22), Paleta.CINZA_CLARO)
				c.draw_string(fonte, Vector2(x + 13, 54 + i * 27), ("E-mail" if i == 0 else "••••••") if certo else ("???" if escolhido >= 0 else "Campo"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Paleta.TINTA)
			c.draw_rect(Rect2(x + 9, 99, w - 18, 24), Paleta.AZUL)
			c.draw_string(fonte, Vector2(x + 16, 118), "Entrar", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Paleta.PAPEL)
		else:
			for i in 3:
				c.draw_rect(Rect2(x + 12 + i * int((w - 24) / 3.0), 99 - i * 17 - pulso, 17, 20 + i * 17 + pulso), Paleta.AZUL if certo else Paleta.ROSA)
			c.draw_string(fonte, Vector2(x + 8, 123), "R$ / mês" if certo else "Números™", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Paleta.TINTA)
		c.draw_rect(Rect2(x + w - 14, 118, 3, 8), Paleta.AZUL if pulso < 2 else Paleta.PAPEL)
	elif tipo == "pipeline":
		var passos: Array = d.get("fluxo", []).duplicate()
		passos.append(str(d["opcoes"][escolhido]) if escolhido >= 0 else "Escolha o próximo nó")
		for i in passos.size():
			c.draw_rect(Rect2(10, 8 + i * 33, 224, 27), Paleta.AZUL if i != pulso else Paleta.VERDE)
			c.draw_string(fonte, Vector2(16, 28 + i * 33), passos[i], HORIZONTAL_ALIGNMENT_LEFT, 210, 17, Paleta.TINTA if i == pulso else Paleta.PAPEL)
	else:
		c.draw_string(fonte, Vector2(12, 24), "agent.run()" if tipo == "agente" else "$ teste --sem-fe", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Paleta.VERDE)
		if escolhido >= 0:
			var palavras := str(d["opcoes"][escolhido]).split(" ")
			var linha := ""
			var y := 48
			for palavra in palavras:
				if fonte.get_string_size(linha + palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > 215:
					c.draw_string(fonte, Vector2(12, y), linha, HORIZONTAL_ALIGNMENT_LEFT, 218, 17, Paleta.AZUL_FOCO)
					y += 18
					linha = ""
				linha += palavra + " "
			c.draw_string(fonte, Vector2(12, y), linha, HORIZONTAL_ALIGNMENT_LEFT, 218, 17, Paleta.AZUL_FOCO)
		else:
			for i in 4:
				c.draw_rect(Rect2(12, 41 + i * 17, 70 + ((i + pulso) % 4) * 32, 5), Paleta.AZUL_FOCO if i % 2 == 0 else Paleta.LILAS)
		c.draw_string(fonte, Vector2(12, 130), "Prévia carregada" if escolhido >= 0 else "Aguardando comando_", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Paleta.AMARELO)
	if _executando:
		c.draw_rect(Rect2(0, 138, 244 * _progresso_execucao, 6), Paleta.VERDE)

func _notificar(texto: String) -> void:
	if is_instance_valid(_toast):
		_toast.queue_free()
	_toast = PanelContainer.new()
	_toast.theme_type_variation = "Janela"
	_toast.position = Vector2(410, 164)
	_toast.size = Vector2(398, 78)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.text = "# Zlack · " + texto
	l.max_lines_visible = 3
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 17)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_child(l)
	add_child(_toast)
	var toast := _toast
	if not Settings.reduzir_movimento:
		toast.position.y = 286
		create_tween().tween_property(toast, "position:y", 164.0, 0.25)
	var referencia: WeakRef = weakref(toast)
	get_tree().create_timer(4).timeout.connect(func():
		var atual: Object = referencia.get_ref()
		if is_instance_valid(atual):
			atual.queue_free())

func _executar(d: Dictionary) -> void:
	if _executando:
		return
	var escolha := int(d.get("selecao", -1))
	if escolha < 0:
		return
	if Settings.reduzir_movimento:
		agir.emit("responder", escolha)
		return
	_executando = true
	_progresso_execucao = 0
	for b in _conteudo.find_children("*", "Button", true, false):
		b.disabled = true
	var tween := create_tween()
	tween.tween_property(self, "_progresso_execucao", 1.0, 0.65)
	tween.tween_callback(func():
		_executando = false
		var atual: Dictionary = Game.state.trabalho.get("jornada", {}).get("desafio", {})
		if atual == d and visible and Game.rodando:
			agir.emit("responder", escolha)
		else:
			atualizar())
